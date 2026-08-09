pipeline {

    agent any

    stages {

        stage('Checkout Application') {
            steps {
                checkout scm
            }
        }

        stage('Check Docker') {
            steps {
                sh 'docker --version'
            }
        }

        stage('Build Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )
                ]) {
                    sh '''
                        docker build --no-cache \
                        -t $DOCKER_USERNAME/springboot-demo:${BUILD_NUMBER} .
                    '''
                }
            }
        }

        stage('Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASSWORD" | docker login \
                        -u "$DOCKER_USERNAME" \
                        --password-stdin

                        docker push $DOCKER_USERNAME/springboot-demo:${BUILD_NUMBER}

                        docker logout
                    '''
                }
            }
        }

        stage('Check Kubernetes') {
            steps {
                sh 'kubectl version --client'
                sh 'kubectl get nodes'
            }
        }

        stage('Checkout Kubernetes Manifests') {
            steps {
                dir('k8s-manifests') {
                    git branch: 'master',
                        url: 'https://github.com/vishalpractice278/k8s-manifests.git'
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                dir('k8s-manifests') {
                    sh '''
                        kubectl apply -f deployment.yaml
                        kubectl apply -f service.yaml
                    '''
                }
            }
        }

        stage('Update Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )
                ]) {
                    sh '''
                        kubectl set image deployment/springboot-demo \
                        springboot-demo=$DOCKER_USERNAME/springboot-demo:${BUILD_NUMBER}
                    '''
                }
            }
        }

        stage('Verify Deployment') {
            steps {
                sh 'kubectl get deployment'
                sh 'kubectl get pods'
                sh 'kubectl get svc'
            }
        }

        stage('Get Application URL') {
            steps {
                  sh 'minikube service springboot-demo-service --url'
            }
        }

    }
}
