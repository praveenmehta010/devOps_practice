pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Getting the source code'
            }
        }

        stage('Build') {
            steps {
                echo 'Building the application'
                sh 'echo "Build successful"'
            }
        }

        stage('Test') {
            steps {
                echo 'Testing the application'
                sh 'test -f app/index.html'
                echo 'Application file exists'
            }
        }

        stage('Deploy') {
            steps {
                 echo 'Deploying application to EC2'
#                sh 'echo "Ready for deployment"'
	         sh '''
			ansible-playbook \
			-i ansible/inventory.ini \
			ansible/site.yaml
			'''
            }
        }
    }
}
