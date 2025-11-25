def deploy(appType, imageName) {
    def config = readYaml file: 'config/pipeline-config.yaml'
    
    switch(config.deployment.target) {
        case 'kubernetes':
            deployToKubernetes(appType, imageName, config)
            break
        case 'docker':
            deployToDocker(appType, imageName, config)
            break
        case 'ansible':
            deployWithAnsible(appType, imageName, config)
            break
        default:
            error "Unsupported deployment target: ${config.deployment.target}"
    }
}

def deployToKubernetes(appType, imageName, config) {
    withCredentials([file(credentialsId: 'kubeconfig', variable: 'KUBECONFIG')]) {
        sh "kubectl set image deployment/${appType}-deployment ${appType}-container=${imageName}"
        sh "kubectl rollout status deployment/${appType}-deployment"
    }
}

def deployToDocker(appType, imageName, config) {
    sh "docker push ${imageName}"
    // Add Docker Swarm or Compose deployment logic here
}

def deployWithAnsible(appType, imageName, config) {
    withCredentials([sshUserPrivateKey(credentialsId: 'ansible-ssh-key', keyFileVariable: 'SSH_KEY')]) {
        sh """
            export ANSIBLE_HOST_KEY_CHECKING=False
            ansible-playbook \
                -i ansible/inventory/${config.deployment.environment} \
                -e app_type=${appType} \
                -e app_name=${config.application.name} \
                -e docker_image=${imageName} \
                ansible/playbooks/site.yml
        """.stripIndent()
    }
}

return this
