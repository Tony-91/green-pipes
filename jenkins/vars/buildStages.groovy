def executeBuild(appType) {
    def config = readYaml file: 'config/pipeline-config.yaml'
    def buildCmd = config.build[appType].build_command
    
    if (buildCmd) {
        sh buildCmd
    } else {
        switch(appType) {
            case 'java':
                sh 'mvn clean package'
                break
            case 'nodejs':
                sh 'npm install'
                sh 'npm run build'
                break
            case 'python':
                sh 'pip install -r requirements.txt'
                break
            default:
                error "Unsupported application type: ${appType}"
        }
    }
}

def executeTests(appType) {
    def config = readYaml file: 'config/pipeline-config.yaml'
    def testCmd = config.build[appType].test_command
    
    if (testCmd) {
        sh testCmd
    } else {
        switch(appType) {
            case 'java':
                sh 'mvn test'
                break
            case 'nodejs':
                sh 'npm test'
                break
            case 'python':
                sh 'pytest'
                break
            default:
                error "Unsupported application type: ${appType}"
        }
    }
}

return this
