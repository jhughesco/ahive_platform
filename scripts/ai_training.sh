#!/bin/bash
# Repository Ingestion Pipeline for aHIve AI Training

REPO_PATH="/root/ansible"
OLLAMA_URL="http://localhost:11434"
CONTEXT_DIR="/opt/apiary/ahive_2_0_0/context"

# Create context storage
mkdir -p $CONTEXT_DIR/{ansible-aviary,ansible-ahive,processed}

ingest_codebase() {
    echo "🔍 Ingesting aHIve codebase for AI training..."
    
    # Create comprehensive codebase context
    cat > $CONTEXT_DIR/ahive_codebase.md << 'EOF'
# aHIve Infrastructure Codebase Context

## Project Structure
- ansible-aviary: Host management with root privileges  
- ansible-ahive: Stack management with qbadm service account

## Architecture Patterns
- Graduated privilege model (root → qbadm)
- Container-based service deployment
- HashiCorp Vault for secrets management
- Multi-host orchestration via Ansible

## Key Technologies
- Docker Compose for service orchestration
- Kong API Gateway for service routing
- PostgreSQL for data persistence
- Ollama for LLM hosting
- Open WebUI for chat interface

## Security Model
- Service account separation (qbadm for stack operations)
- SSH key-based authentication
- Vault-managed secrets
- Container isolation
- LXC unprivileged containers
EOF

    # Process Ansible playbooks for patterns
    echo "📋 Processing Ansible playbooks..."
    if [ -d "$REPO_PATH" ]; then
        find $REPO_PATH -name "*.yml" -type f | head -20 | while read -r file; do
            echo "## $(basename "$file")" >> $CONTEXT_DIR/ansible_patterns.md
            echo '```yaml' >> $CONTEXT_DIR/ansible_patterns.md
            head -30 "$file" >> $CONTEXT_DIR/ansible_patterns.md
            echo '```' >> $CONTEXT_DIR/ansible_patterns.md
            echo "" >> $CONTEXT_DIR/ansible_patterns.md
        done
        echo "✅ Ansible patterns documented"
    fi
    
    # Process Docker Compose templates
    echo "🐳 Processing Docker templates..."
    if [ -d "$REPO_PATH" ]; then
        find $REPO_PATH -name "*.j2" -type f | while read -r file; do
            echo "## $(basename "$file")" >> $CONTEXT_DIR/docker_patterns.md
            echo '```yaml' >> $CONTEXT_DIR/docker_patterns.md
            cat "$file" >> $CONTEXT_DIR/docker_patterns.md
            echo '```' >> $CONTEXT_DIR/docker_patterns.md
            echo "" >> $CONTEXT_DIR/docker_patterns.md
        done
        echo "✅ Docker patterns documented"
    fi
    
    echo "✅ Repository context created in $CONTEXT_DIR"
}

test_model() {
    local model_name="$1"
    echo "🧪 Testing $model_name with aHIve context..."
    
    local test_prompt="Analyze the aHIve platform architecture: graduated privileges, container orchestration, Vault secrets management, and multi-host deployment patterns. What are the key security considerations?"
    
    curl -s -X POST "$OLLAMA_URL/api/generate" \
        -H "Content-Type: application/json" \
        -d "{
            \"model\": \"$model_name\",
            \"prompt\": \"$test_prompt\",
            \"stream\": false
        }" | jq -r '.response // "Error: No response"' | head -20
}

create_specialized() {
    echo "🎯 Creating aHIve-specialized models..."
    
    local base_models=("codellama:7b" "qwen2.5-coder:7b" "llama3.1:8b")
    local names=("ahive-dev" "ahive-coder" "ahive-docs")
    
    for i in "${!base_models[@]}"; do
        local base="${base_models[$i]}"
        local name="${names[$i]}" 
        echo "Creating $name from $base..."
        
        # Check if base model exists
        if curl -s "$OLLAMA_URL/api/tags" | jq -r '.models[].name' | grep -q "^$base$"; then
            echo "📥 Base model $base available"
            # Could add modelfile creation here for fine-tuning
        else
            echo "⚠️  Base model $base not found, skipping $name"
        fi
    done
}

case "$1" in
    ingest)
        ingest_codebase
        ;;
    test)
        test_model "${2:-codellama:7b}"
        ;;
    create)
        create_specialized
        ;;
    *)
        echo "aHIve AI Training Pipeline"
        echo "Usage: $0 {ingest|test|create} [model_name]"
        echo ""
        echo "Commands:"
        echo "  ingest                    # Ingest codebase for training context"
        echo "  test [model]             # Test model understanding"  
        echo "  create                   # Create specialized model variants"
        echo ""
        echo "Examples:"
        echo "  $0 ingest"
        echo "  $0 test qwen2.5-coder:7b"
        echo "  $0 test llama3.1:8b"
        echo "  $0 create"
        ;;
esac