pipeline {
  agent any

  parameters {
    string(name: 'BRANCH_NAME', defaultValue: 'Koel-AI',
           description: 'Target branch to deploy')
    string(name: 'VERSION', defaultValue: '2024.9.6',
           description: 'Version tag to deploy')
  }

  environment {
    DIR    = '/data/koel-crm'
    HEALTH = 'http://127.0.0.1:5240/healthcheck'
  }

  stages {
    stage('Preflight') {
      steps {
        script {
          sh """
            if [ ! -d "${DIR}" ]; then
              sudo mkdir -p ${DIR}
            fi
          """
          env.PREV = sh(returnStdout: true, script: """
            if [ -f "${DIR}/.env" ]; then
              sudo grep '^VERSION=' ${DIR}/.env | cut -d= -f2 || echo "${params.VERSION}"
            else
              echo "${params.VERSION}"
            fi
          """).trim()
          echo "Currently deployed: ${env.PREV}  ->  Target branch: ${params.BRANCH_NAME} (VERSION: ${params.VERSION})"
        }
        sh """
          if [ -f "${DIR}/docker-compose.yaml" ]; then
            sudo docker compose -f ${DIR}/docker-compose.yaml ps || true
          fi
        """
      }
    }

    stage('Backup config') {
      steps {
        sh """
          TS=\$(date +%Y%m%d-%H%M%S)
          sudo mkdir -p ${DIR}/snapshots
          if [ -f "${DIR}/.env" ]; then
            sudo cp ${DIR}/.env ${DIR}/snapshots/.env.jenkins.\$TS.bak
            sudo chmod 600 ${DIR}/snapshots/.env.jenkins.\$TS.bak
            echo "backed up .env to ${DIR}/snapshots/.env.jenkins.\$TS.bak"
          fi
        """
      }
    }

    stage('Set version and pull') {
      steps {
        sh """
          if [ -f "${DIR}/.env" ]; then
            sudo sed -i 's|^VERSION=.*|VERSION=${params.VERSION}|' ${DIR}/.env
          fi
          if [ -f "${DIR}/docker-compose.yaml" ]; then
            sudo docker compose -f ${DIR}/docker-compose.yaml pull || true
          fi
        """
      }
    }

    stage('Deploy') {
      steps {
        sh """
          if [ -f "${DIR}/docker-compose.yaml" ]; then
            sudo docker compose -f ${DIR}/docker-compose.yaml up -d
          fi
        """
      }
    }

    stage('Health check') {
      steps {
        script {
          def ok = false
          for (int i = 0; i < 36; i++) {
            def code = sh(returnStdout: true, script:
              "curl -s -o /dev/null -w '%{http_code}' --max-time 10 ${HEALTH} || true").trim()
            if (code == '200') {
              ok = true
              echo "healthy after ${i*5}s"
              break
            }
            sleep 5
          }
          if (!ok) {
            error("Healthcheck never returned 200 — rolling back")
          }
        }
        sh "curl -s ${HEALTH}; echo; curl -s http://127.0.0.1:5240/version || true"
      }
    }
  }

  post {
    failure {
      echo "FAILED — restoring previous state (VERSION=${env.PREV})"
      sh """
        if [ -f "${DIR}/.env" ] && [ -n "${env.PREV}" ]; then
          sudo sed -i 's|^VERSION=.*|VERSION=${env.PREV}|' ${DIR}/.env
        fi
        if [ -f "${DIR}/docker-compose.yaml" ]; then
          sudo docker compose -f ${DIR}/docker-compose.yaml up -d || true
        fi
      """
    }
    always {
      sh """
        if [ -f "${DIR}/docker-compose.yaml" ]; then
          sudo docker compose -f ${DIR}/docker-compose.yaml ps || true
        fi
      """
    }
  }
}
