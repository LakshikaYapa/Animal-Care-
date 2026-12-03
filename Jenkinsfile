pipeline {
    agent any

    environment {
        DOCKERHUB_NAMESPACE = 'senura2002'
        FRONTEND_IMAGE = "${DOCKERHUB_NAMESPACE}/pawcare-frontend"
        BACKEND_IMAGE  = "${DOCKERHUB_NAMESPACE}/pawcare-backend"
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

                        printf 'Using Docker endpoint: %s\\n' "$DOCKER_HOST"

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
    }
}
