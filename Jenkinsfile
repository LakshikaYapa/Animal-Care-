pipeline {
    agent any

    environment {
        DOCKERHUB_NAMESPACE = 'senura2002'
        FRONTEND_IMAGE = "${DOCKERHUB_NAMESPACE}/pawcare-frontend"
        BACKEND_IMAGE  = "${DOCKERHUB_NAMESPACE}/pawcare-backend"
        TF_STATE_PATH  = '/var/lib/jenkins/pawcare.tfstate'
        ANSIBLE_HOST_KEY_CHECKING = 'False'
    }

    stages {
        stage('Checkout & Info') {
            steps {
                sh 'git log -1 --oneline'
            }
        }

        stage('Test Frontend') {
            steps {
                sh '''
                    set +x
                    if [ -n "${DOCKER_CONTEXT:-}" ] || [ -z "${DOCKER_HOST:-}" ]; then
                        docker_host=$(docker context inspect "$(docker context show)" \
                            --format '{{.Endpoints.docker.Host}}')
                    else
                        docker_host="$DOCKER_HOST"
                    fi
                    unset DOCKER_CONTEXT
                    export DOCKER_HOST="$docker_host"

                    docker run --rm -v "$PWD/frontend:/app:ro" -w /app node:24-bookworm-slim npm test
                '''
            }
        }

        stage('Build Docker Images') {
            steps {
                sh '''
                    set +x
                    if [ -n "${DOCKER_CONTEXT:-}" ] || [ -z "${DOCKER_HOST:-}" ]; then
                        docker_host=$(docker context inspect "$(docker context show)" \
                            --format '{{.Endpoints.docker.Host}}')
                    else
                        docker_host="$DOCKER_HOST"
                    fi
                    unset DOCKER_CONTEXT
                    export DOCKER_HOST="$docker_host"

                    docker build -t "${BACKEND_IMAGE}:latest" -t "${BACKEND_IMAGE}:${BUILD_NUMBER}" ./Backend
                    docker build -t "${FRONTEND_IMAGE}:latest" -t "${FRONTEND_IMAGE}:${BUILD_NUMBER}" ./frontend
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'DockerHub',
                    usernameVariable: 'DOCKERHUB_USER',
                    passwordVariable: 'DOCKERHUB_TOKEN'
                )]) {
                    sh '''
                        set +x
                        if [ -n "${DOCKER_CONTEXT:-}" ] || [ -z "${DOCKER_HOST:-}" ]; then
                            docker_host=$(docker context inspect "$(docker context show)" \
                                --format '{{.Endpoints.docker.Host}}')
                        else
                            docker_host="$DOCKER_HOST"
                        fi
                        unset DOCKER_CONTEXT
                        export DOCKER_HOST="$docker_host"

                        DOCKER_CONFIG=$(mktemp -d)
                        export DOCKER_CONFIG
                        trap 'rm -rf "$DOCKER_CONFIG"' EXIT

                        printf '%s' "$DOCKERHUB_TOKEN" |
                            docker login --username "$DOCKERHUB_USER" --password-stdin

                        docker push "${BACKEND_IMAGE}:latest"
                        docker push "${BACKEND_IMAGE}:${BUILD_NUMBER}"
                        docker push "${FRONTEND_IMAGE}:latest"
                        docker push "${FRONTEND_IMAGE}:${BUILD_NUMBER}"
                    '''
                }
            }
        }

        stage('Terraform Provision Azure VM') {
            steps {
                withCredentials([
                    string(credentialsId: 'ARM_CLIENT_ID', variable: 'ARM_CLIENT_ID'),
                    string(credentialsId: 'ARM_CLIENT_SECRET', variable: 'ARM_CLIENT_SECRET'),
                    string(credentialsId: 'ARM_TENANT_ID', variable: 'ARM_TENANT_ID'),
                    string(credentialsId: 'ARM_SUBSCRIPTION_ID', variable: 'ARM_SUBSCRIPTION_ID')
                ]) {
                    sh '''
                        cd terraform
                        terraform init -input=false
                        terraform apply -auto-approve -input=false -state="${TF_STATE_PATH}"
                    '''
                    script {
                        env.VM_IP = sh(
                            script: "terraform -chdir=terraform output -raw -state=${env.TF_STATE_PATH} vm_public_ip",
                            returnStdout: true
                        ).trim()
                        echo "Azure VM Public IP: ${env.VM_IP}"
                    }
                }
            }
        }

        stage('Ansible Deploy to Azure VM') {
            steps {
                withCredentials([
                    sshUserPrivateKey(credentialsId: 'azure-vm-ssh', keyFileVariable: 'SSH_KEY', usernameVariable: 'SSH_USER'),
                    string(credentialsId: 'MONGODB_URI', variable: 'MONGODB_URI'),
                    string(credentialsId: 'JWT_SECRET', variable: 'JWT_SECRET')
                ]) {
                    sh '''
                        set +x
                        cat << INVENTORY > ansible/inventory.ini
[azure_vm]
${VM_IP} ansible_user=${SSH_USER}
INVENTORY

                        ansible-playbook -i ansible/inventory.ini \
                            --private-key "$SSH_KEY" \
                            ansible/playbook.yml
                    '''
                }
            }
        }

        stage('Verify Live Deployment') {
            steps {
                sh '''
                    echo "Checking PawCare Frontend & API Health at http://${VM_IP} ..."
                    curl -f "http://${VM_IP}/" > /dev/null
                    curl -f "http://${VM_IP}/api/health"
                    echo ""
                    echo "LIVE URL: http://${VM_IP}"
                '''
            }
        }
    }
}
