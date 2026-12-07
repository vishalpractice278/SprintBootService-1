
pipeline {

    agent any

    environment {
        IMAGE_NAME = 'springboot-demo'
        GITOPS_REPO = 'https://github.com/vishalpractice278/k8s-manifests.git'
        GITOPS_BRANCH = 'git-jenkins-argoCD-practice'
    }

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
                        -t $DOCKER_USERNAME/$IMAGE_NAME:${BUILD_NUMBER} .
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

                        docker push $DOCKER_USERNAME/$IMAGE_NAME:${BUILD_NUMBER}

                        docker logout
                    '''
                }
            }
        }

        stage('Update GitOps Repository') {
            steps {
                dir('k8s-manifests') {

                    deleteDir()

                    git branch: "${GITOPS_BRANCH}",
                        credentialsId: 'github-gitops',
                        url: "${GITOPS_REPO}"

                    sh '''
                        set -e

                        echo "Updating Kubernetes manifest..."

                        sed -i.bak -E \
                        "s|(image:[[:space:]]*vishal278305/springboot-demo:).*|\\1${BUILD_NUMBER}|" \
                        deployment.yaml

                        rm -f deployment.yaml.bak

                        echo "Updated image:"
                        grep 'image:' deployment.yaml

                        git config user.name "vishalpractice278"
                        git config user.email "vishalnainav278@gmail.com"

                        git add deployment.yaml

                        if ! git diff --cached --quiet; then
                            git commit -m "Update Spring Boot image to ${BUILD_NUMBER}"
                        else
                            echo "No manifest changes detected"
                        fi
                    '''

                    withCredentials([
                        gitUsernamePassword(
                            credentialsId: 'github-gitops',
                            gitToolName: 'Default'
                        )
                    ]) {
                        sh 'git push origin HEAD:${GITOPS_BRANCH}'
                    }
                }
            }
        }

        stage('Verify GitOps Update') {
            steps {
                dir('k8s-manifests') {
                    sh '''
                        echo "Latest GitOps commit:"
                        git log -1 --oneline

                        echo "Deployment image in Git:"
                        grep 'image:' deployment.yaml
                    '''
                }
            }
        }

    }

}
