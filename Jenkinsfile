pipeline {
    agent any
    
    stages {
        stage('Preparar Herramientas') {
            steps {
                sh 'docker build -t terraform-tool -f docker/Dockerfile.terraform .'
                sh 'docker build -t ansible-tool -f docker/Dockerfile.ansible .'
            }
        }
        
        stage('Terraform Apply') {
            steps {
                // Inyectamos los volúmenes de Jenkins y el socket de Docker
                sh '''
                    docker run --rm --volumes-from jenkins -v /var/run/docker.sock:/var/run/docker.sock -w $WORKSPACE/terraform terraform-tool init
                    docker run --rm --volumes-from jenkins -v /var/run/docker.sock:/var/run/docker.sock -w $WORKSPACE/terraform terraform-tool apply -auto-approve
                    docker run --rm --volumes-from jenkins -v /var/run/docker.sock:/var/run/docker.sock -w $WORKSPACE/terraform terraform-tool output -raw vm_ip > output_ip.txt
                '''
            }
        }
        
        stage('Wait for SSH') {
            steps {
                echo 'Dando 20 segundos para que el contenedor Ubuntu instale y levante el servicio SSH...'
                sleep time: 20, unit: 'SECONDS'
            }
        }
        
        stage('Ansible Deploy') {
            steps {
                sh '''
                    VM_IP=$(cat output_ip.txt)
                    sed -i "s/192.168.56.30/$VM_IP/g" ansible/inventory.ini
                    docker run --rm --volumes-from jenkins -w $WORKSPACE/ansible ansible-tool -i inventory.ini playbook.yml
                '''
            }
        }
        
        stage('Verificación Final') {
            steps {
                sh '''
                    VM_IP=$(cat output_ip.txt)
                    curl -Is http://$VM_IP | head -n 1
                    curl -Is http://$VM_IP:9090 | head -n 1
                    curl -Is http://$VM_IP:3000 | head -n 1
                '''
            }
        }
    }
}