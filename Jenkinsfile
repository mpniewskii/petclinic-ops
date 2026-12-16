def runCommand(String command, boolean returnStatus = false) {
    if (isUnix()) {
        return sh(script: command, returnStatus: returnStatus)
    } else {
        return bat(script: command, returnStatus: returnStatus)
    }
}

pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
    }

    tools {
        jdk 'Java'
    }

    environment {
        DOCKER_IMAGE = "petclinic:${env.BUILD_NUMBER}"
    }

    stages {
        stage('Operations') {
            steps {
                checkout scm
            }
        }

        stage('Application') {
            steps {
                dir('app') {
                    git url: 'https://github.com/spring-projects/spring-petclinic.git', branch: 'main'
                }
            }
        }

        stage('Environment') {
            steps {
                script {
                    runCommand('java -version')
                    runCommand('docker version')
                }
            }
        }

        stage('Build') {
            steps {
                dir('app') {
                    script {
                        def mavenCmd = isUnix()
                            ? 'sh ./mvnw clean package "-Dtest=!PostgresIntegrationTests,!MySqlIntegrationTests"'
                            : 'mvnw.cmd clean package "-Dtest=!PostgresIntegrationTests,!MySqlIntegrationTests"'
                        runCommand(mavenCmd)
                    }
                }
            }
            post {
                always {
                    junit allowEmptyResults: true, testResults: 'app/target/surefire-reports/*.xml'
                }
            }
        }

        stage('Image') {
            steps {
                script {
                    echo "Budowanie obrazu: ${env.DOCKER_IMAGE}"
                    docker.build(env.DOCKER_IMAGE)
                }
            }
        }

        stage('Run') {
            steps {
                script {
                    runCommand("docker rm -f burger-petclinic", true)
                    runCommand("docker run -d --name burger-petclinic -p 127.0.0.1:8090:8080 -e MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE=health ${env.DOCKER_IMAGE}")
                }
            }
        }

        stage('After Run') {
            steps {
                script {
                    runCommand('docker ps --filter "name=burger-petclinic"')
                    echo "Pipeline przeszedl do etapu After Run - kontener burger-petclinic dziala w tle."
                }
            }
        }
    }
}
