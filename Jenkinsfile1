// pipeline {

//     agent any

//     environment {
//         IMAGE_NAME = "YOUR_DOCKERHUB_USERNAME/springboot-demo"
//         IMAGE_TAG = "${BUILD_NUMBER}"
//     }

//     stages {

//         stage('Checkout') {
//             steps {
//                 checkout scm
//             }
//         }

//         stage('Build Docker Image') {
//             steps {
//                 sh 'docker build -t $IMAGE_NAME:$IMAGE_TAG .'
//             }
//         }

//         stage('Docker Login') {
//             steps {
//                 withCredentials([usernamePassword(
//                     credentialsId: 'dockerhub',
//                     usernameVariable: 'DOCKER_USER',
//                     passwordVariable: 'DOCKER_PASS')]) {

//                     sh '''
//                     echo $DOCKER_PASS | docker login -u $DOCKER_USER --password-stdin
//                     '''
//                 }
//             }
//         }

//         stage('Push Image') {
//             steps {
//                 sh 'docker push $IMAGE_NAME:$IMAGE_TAG'
//             }
//         }

//         stage('Deploy to Kubernetes') {
//             steps {
//                 sh '''
//                 kubectl set image deployment/springboot-app \
//                 springboot-app=$IMAGE_NAME:$IMAGE_TAG

//                 kubectl rollout status deployment/springboot-app
//                 '''
//             }
//         }

//     }

// }


//practice::2
// pipeline {

//     agent any

//     stages {

//         stage('Checkout') {
//             steps {
//                 checkout scm
//             }
//         }

//         stage('Check Docker') {
//             steps {
//                 sh 'docker --version'
//             }
//         }

//         stage('Build Docker Image') {
//             steps {
//                 sh 'docker build -t springboot-demo:${BUILD_NUMBER} .'
//             }
//         }

//         // stage('Verify Docker Image') {
//         //     steps {
//         //         sh 'docker images springboot-demo'
//         //     }
//         // }

//         stage('Tag Image') {
//             steps {
//                 sh 'docker tag springboot-demo:${BUILD_NUMBER} vishal278305/springboot-demo:${BUILD_NUMBER}'
//             }
//         }

//         stage('Push to Docker Hub') {
//             steps {
//                 withCredentials([
//                     usernamePassword(
//                         credentialsId: 'dockerhub',
//                         usernameVariable: 'DOCKER_USERNAME',
//                         passwordVariable: 'DOCKER_PASSWORD'
//                     )
//                 ]) {
//                     sh '''
//                         echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USERNAME" --password-stdin
//                         docker push vishal278305/springboot-demo:${BUILD_NUMBER}
                        
//                     '''
//                 }
//             }
//         }
//     }
// }

//practice::3
pipeline {

    agent any

    stages {

        stage('Checkout') {
            steps {
                checkout scm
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
                      # docker build -t $DOCKER_USERNAME/springboot-demo:${BUILD_NUMBER} .
                        docker build --no-cache -t $DOCKER_USERNAME/springboot-demo:${BUILD_NUMBER} .
                    '''
                }
            }
        }

        stage('Push to Docker Hub') {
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

                        # docker logout
                    '''
                }
            }
        }
    }
}