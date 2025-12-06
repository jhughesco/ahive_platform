# aHIVE Platform

Distributed AI-powered automation platform with LLM integration.

## Architecture

- **HashiCorp Vault**: Secrets management
- **PostgreSQL**: Data persistence  
- **Kong API Gateway**: Service routing and security
- **Ollama**: LLM hosting and management
- **Open WebUI**: Chat interface for AI models
- **pgAdmin**: Database administration

## AI Models

- **CodeLlama 7B**: Primary development assistant
- **Qwen2.5-Coder 7B**: Codebase analysis and patterns
- **Llama 3.1 8B**: Documentation and explanations

## Directory Structure

```
ahive-platform/
├── docker-compose/          # Stack definitions
├── scripts/                 # Management and AI training tools
├── configs/                 # Configuration templates
└── docs/                   # Documentation
```

## Deployment

This platform is designed to be deployed via ansible-aviary infrastructure management.

### Version-Controlled Deployment

```bash
# Deploy specific version
ansible-playbook deploy_ahive_stack.yml -e "ahive_version=v1.0.0"

# Deploy from branch
ansible-playbook deploy_ahive_stack.yml -e "ahive_version=feature/new-model"
```

## Management Scripts

- `scripts/ai_training.sh`: Repository ingestion and model training
- `scripts/model_manager.sh`: LLM model lifecycle management  
- `scripts/ai_validation.sh`: Platform validation and testing

## Security Model

- Graduated privilege separation (qbadm service account)
- Container isolation with host networking for LXC compatibility
- SSH key-based authentication
- Vault-managed credential storage

## AI Integration

The platform provides specialized AI assistance for:
- Infrastructure code development
- Ansible playbook creation and optimization
- Docker Compose service orchestration
- Security best practices guidance
