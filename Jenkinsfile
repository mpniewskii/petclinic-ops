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
        PROXY_IMAGE = "burger-proxy:${env.BUILD_NUMBER}"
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

        stage('Network') {
            steps {
                script {
                    def networkStatus = runCommand('docker network inspect burger-net', true)
                    if (networkStatus != 0) {
                        runCommand('docker network create burger-net')
                    }
                }
            }
        }

        stage('Database') {
            steps {
                script {
                    runCommand('docker volume create burger-db-data')
                    def dbStatus = runCommand('docker container inspect burger-db', true)
                    if (dbStatus != 0) {
                        runCommand('docker run -d --name burger-db --network burger-net -v burger-db-data:/var/lib/postgresql/data -e POSTGRES_DB=petclinic -e POSTGRES_USER=petclinic -e POSTGRES_PASSWORD=petclinic postgres:17-alpine')
                    } else {
                        runCommand('docker start burger-db')
                    }
                }
                retry(15) {
                    sleep(time: 2, unit: 'SECONDS')
                    script {
                        runCommand('docker exec burger-db pg_isready -U petclinic -d petclinic')
                    }
                }
            }
        }

        stage('Run') {
            steps {
                script {
                    runCommand("docker rm -f burger-petclinic", true)
                    runCommand("docker run -d --name burger-petclinic --network burger-net -p 127.0.0.1:8090:8080 -e MANAGEMENT_ENDPOINTS_WEB_EXPOSURE_INCLUDE=health ${env.DOCKER_IMAGE}")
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

        stage('Connection') {
            steps {
                script {
                    runCommand('docker run --rm --network burger-net curlimages/curl:8.18.0 --fail --silent --show-error --retry 20 --retry-delay 2 --retry-all-errors http://burger-petclinic:8080/actuator/health')
                }
            }
        }

        stage('Proxy') {
            steps {
                script {
                    echo "Budowanie obrazu proxy: ${env.PROXY_IMAGE}"
                    docker.build(env.PROXY_IMAGE, 'nginx')
                    runCommand("docker run --rm --network burger-net ${env.PROXY_IMAGE} nginx -t")
                    runCommand("docker rm -f burger-proxy", true)
                    runCommand("docker run -d --name burger-proxy --network burger-net -p 127.0.0.1:8091:80 ${env.PROXY_IMAGE}")
                }
            }
        }

        stage('Entry Point') {
            steps {
                script {
                    runCommand('docker run --rm --network burger-net curlimages/curl:8.18.0 --fail --silent --show-error --retry 5 --retry-delay 2 --retry-all-errors --output /dev/null http://burger-proxy/')
                }
            }
        }
    }
}
