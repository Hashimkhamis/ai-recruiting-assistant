#!/bin/bash

# 🚀 Tasky Application Startup Script
# This script will clean, build, and run both backend and frontend

echo "🚀 Starting Tasky Application..."
echo "================================="

# Function to check if a command was successful
check_success() {
    if [ $? -ne 0 ]; then
        echo "❌ Error: $1 failed!"
        exit 1
    fi
}

# Function to check if port is in use and kill process
kill_port() {
    local port=$1
    local pid=$(lsof -ti:$port)
    if [ ! -z "$pid" ]; then
        echo "🔄 Killing existing process on port $port (PID: $pid)"
        kill -9 $pid
        sleep 2
    fi
}

# Kill any existing processes on our ports
echo "🧹 Cleaning up existing processes..."
kill_port 8080
kill_port 3000

# Step 1: Backend - Clean, Build, and Run
echo ""
echo "🔧 Step 1: Backend Setup"
echo "========================"
cd backend || { echo "❌ Backend folder not found!"; exit 1; }

echo "🧹 Cleaning backend..."
./gradlew clean
check_success "Backend clean"

echo "🔨 Building backend..."
./gradlew build
check_success "Backend build"

echo "🚀 Starting backend server..."
nohup ./gradlew bootRun > ../backend.log 2>&1 &
BACKEND_PID=$!
echo "✅ Backend started (PID: $BACKEND_PID) - Running on http://localhost:8080"

# Wait for backend to start
echo "⏳ Waiting for backend to start..."
sleep 15

# Check if backend is responding
echo "🔍 Checking backend health..."
for i in {1..10}; do
    if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
        echo "✅ Backend is healthy!"
        break
    elif [ $i -eq 10 ]; then
        echo "❌ Backend failed to start properly"
        echo "📄 Check backend.log for details"
        tail -20 ../backend.log
        exit 1
    else
        echo "⏳ Still waiting... (attempt $i/10)"
        sleep 3
    fi
done

# Step 2: Frontend - Test and Run
echo ""
echo "🎨 Step 2: Frontend Setup"
echo "========================="
cd ../frontend || { echo "❌ Frontend folder not found!"; exit 1; }

echo "🧪 Running Flutter tests..."
flutter test
check_success "Flutter tests"

echo "🔍 Analyzing Flutter code..."
flutter analyze --no-congratulate
if [ $? -ne 0 ]; then
    echo "⚠️  Warning: Flutter analysis found issues, but continuing..."
fi

echo "🌐 Starting Flutter web app on Chrome..."
echo "✅ Frontend will be available at http://localhost:3000"
echo ""
echo "🎉 Both applications are starting!"
echo "📱 Backend: http://localhost:8080"
echo "🌐 Frontend: http://localhost:3000"
echo ""
echo "📝 To stop backend: kill $BACKEND_PID"
echo "📝 To stop frontend: Press Ctrl+C"
echo ""

# Run Flutter with Chrome (this will run in foreground)
flutter run -d chrome --web-port 3000 