#!/bin/bash

echo "=================================================="
echo "🚀 LangGraph RAG POC - Quick Start"
echo "=================================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Start Weaviate
echo "1️⃣  Starting Weaviate..."
docker-compose up -d

echo "   Waiting for Weaviate to start..."
sleep 10

# Check Weaviate health
if curl -s http://localhost:8080/v1/.well-known/ready | grep -q "true"; then
    echo "   ✓ Weaviate is ready!"
else
    echo "   ⚠️  Weaviate may not be ready yet. Waiting 10 more seconds..."
    sleep 10
fi

echo ""

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "2️⃣  Installing dependencies..."
    npm install
    echo "   ✓ Dependencies installed!"
    echo ""
else
    echo "2️⃣  ✓ Dependencies already installed"
    echo ""
fi

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "3️⃣  Creating .env file..."
    cp .env.example .env
    echo ""
    echo "   ⚠️  Please edit .env and add your Google Gemini API key:"
    echo "   GOOGLE_API_KEY=your_key_here"
    echo ""
    echo "   Get free API key: https://makersuite.google.com/app/apikey"
    echo ""
    exit 0
fi

echo "3️⃣  ✓ .env file exists"
echo ""

# Setup Weaviate
echo "4️⃣  Setting up Weaviate database..."
npm run setup-weaviate

echo ""
echo "=================================================="
echo "✅ Setup Complete!"
echo "=================================================="
echo ""
echo "Try these commands:"
echo ""
echo "  npm run test-agent    # Run automated tests"
echo "  npm start             # Interactive chat"
echo ""
echo "Or visit: http://localhost:8080/v1/schema"
echo ""
