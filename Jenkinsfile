
pipeline {
    agent any

    parameters {
        booleanParam(
            name: 'autoApprove',
            defaultValue: false,
            description: 'Automatically run Terraform apply after generating the plan?'
        )
    }

    environment {
        ARM_CLIENT_ID       = credentials('AZURE_CLIENT_ID')
        ARM_CLIENT_SECRET   = credentials('AZURE_CLIENT_SECRET')
        ARM_TENANT_ID      = credentials('AZURE_TENANT_ID')
        ARM_SUBSCRIPTION_ID = credentials('AZURE_SUBSCRIPTION_ID')

        // Required when Terraform uses Azure Storage remote backend
        ARM_ACCESS_KEY      = credentials('AZURE_STORAGE_ACCESS_KEY')
    }

    stages {

        stage('Checkout') {
            steps {
                dir('terraform') {
                    git url: 'https://github.com/devopsc91-collab/Terraform-Jenkins-Azure.git',
                        branch: 'main'
                }
            }
        }

        stage('Terraform Init') {
            steps {
                dir('terraform') {
                    sh 'terraform init'
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                dir('terraform') {
                    sh 'terraform plan -out=tfplan'
                    sh 'terraform show -no-color tfplan > tfplan.txt'
                }
            }
        }

        stage('Approval') {
            when {
                expression {
                    return !params.autoApprove
                }
            }

            steps {
                script {
                    def plan = readFile('terraform/tfplan.txt')

                    input(
                        message: 'Do you want to apply the Terraform plan to Azure?',
                        ok: 'Approve Terraform Apply',
                        parameters: [
                            text(
                                name: 'Plan',
                                description: 'Review the Terraform plan before approving',
                                defaultValue: plan
                            )
                        ]
                    )
                }
            }
        }

        stage('Terraform Apply') {
            steps {
                dir('terraform') {
                    sh 'terraform apply -input=false tfplan'
                }
            }
        }
    }

    post {
        success {
            echo 'Terraform deployment to Azure completed successfully!'
        }

        failure {
            echo 'Azure Terraform pipeline failed. Review the Jenkins console logs.'
        }

        always {
            archiveArtifacts(
                artifacts: 'terraform/tfplan.txt',
                allowEmptyArchive: true
            )
        }
    }
}
