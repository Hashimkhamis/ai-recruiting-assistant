#!/bin/bash

# 🚀 Quick Start - Tasky Application
echo "🚀 Quick Starting Tasky..."

# Kill existing processes
lsof -ti:8080 | xargs kill -9 2>/dev/null
lsof -ti:3000 | xargs kill -9 2>/dev/null

# Start backend in background
cd backend && ./gradlew clean build && nohup ./gradlew bootRun > ../backend.log 2>&1 &

# Wait and start frontend
sleep 15 && cd ../frontend && flutter test && flutter run -d chrome --web-port 3000 