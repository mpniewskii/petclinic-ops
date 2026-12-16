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
    }
}
