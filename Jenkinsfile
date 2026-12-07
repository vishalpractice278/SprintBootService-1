
pipeline {
    agent any
    environment {
        IMAGE_NAME = 'springboot-demo'
        GITOPS_REPO = 'https://github.com/vishalpractice278/k8s-manifests.git'
        GITOPS_BRANCH = 'argoCD-practice-with-jenkins'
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
                        set -e

                        docker build --no-cache \
                            -t "$DOCKER_USERNAME/$IMAGE_NAME:$BUILD_NUMBER" .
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
                        set -e

                        echo "$DOCKER_PASSWORD" | docker login \
                            -u "$DOCKER_USERNAME" \
                            --password-stdin

                        docker push "$DOCKER_USERNAME/$IMAGE_NAME:$BUILD_NUMBER"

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

                        FILE="Deployment.yaml"

                        echo "========== GitOps Repository =========="
                        git branch --show-current
                        git log -1 --oneline

                        test -f "$FILE" || {
                            echo "ERROR: $FILE not found"
                            exit 1
                        }

                        echo "========== Original Image =========="
                        grep 'image:' "$FILE"

                        python3 - <<'PY'
import os
import re

tag = os.environ['BUILD_NUMBER']
image_name = 'vishal278305/springboot-demo'
path = 'Deployment.yaml'

with open(path, 'r') as file:
    content = file.read()

pattern = (
    r'(^[ \\t]*image:[ \\t]*)'
    + re.escape(image_name)
    + r':[A-Za-z0-9_.-]+'
)

updated, count = re.subn(
    pattern,
    lambda match: match.group(1) + image_name + ':' + tag,
    content,
    flags=re.MULTILINE
)

if count != 1:
    raise SystemExit(
        f"Expected exactly one matching image line, found {count}"
    )

with open(path, 'w') as file:
    file.write(updated)

print(f"Updated image tag to: {tag}")
PY

                        echo "========== Updated Image =========="
                        grep 'image:' "$FILE"

                        git config user.name "vishalpractice278"
                        git config user.email "vishalnainav278@gmail.com"

                        git add -f -- "$FILE"

                        echo "========== Staged Difference =========="
                        git diff --cached -- "$FILE"

                        if ! git diff --cached --quiet; then
                            git commit -m "Update Spring Boot image to ${BUILD_NUMBER}"
                        else
                            echo "No changes to commit."
                        fi

                        echo "========== Local Git Status =========="
                        git status --short
                        git log -1 --oneline
                    '''

                    withCredentials([
                        gitUsernamePassword(
                            credentialsId: 'github-gitops',
                            gitToolName: 'Default'
                        )
                    ]) {
                        sh '''
                            set -e

                            echo "========== Push GitOps Changes =========="
                            git push origin HEAD:$GITOPS_BRANCH

                            echo "========== Verify Remote GitHub =========="
                            git fetch origin $GITOPS_BRANCH

                            git show origin/$GITOPS_BRANCH:Deployment.yaml | grep 'image:'
                        '''
                    }
                }
            }
        }
    }
}
