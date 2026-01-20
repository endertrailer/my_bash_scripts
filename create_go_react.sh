#!/bin/bash

set -e

if [ -z "$1" ]; then
    echo "Usage: ./create_go_react.sh <project-name>"
    exit 1
fi

PROJECT_NAME="$1"

echo "Initializing Go and React project: $PROJECT_NAME"

mkdir "$PROJECT_NAME"
cd "$PROJECT_NAME"

echo "Setting up Go backend..."
mkdir backend
cd backend
echo "Enter module name:"
read moduleName
go mod init moduleName
cat <<EOF >main.go

package main

import (
	"embed"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
)

var ui embed.FS

func main() {
	router := gin.Default()
	// mux := http.NewServeMux()
	// mux.HandleFunc("/api/hello", func(w http.ResponseWriter, r *http.Request) {
	// 	w.Write([]byte("Hello from Go!"))
	// })

	// Allow the React frontend port
	config := cors.DefaultConfig()
	config.AllowOrigins = []string{"http://localhost:5173"} // Remove the trailing slash
	config.AllowMethods = []string{"GET", "POST", "PUT", "DELETE"}
	router.Use(cors.New(config))
	// handler := c.Handler(mux)
	// http.ListenAndServe(":8080", handler)
	router.GET("/api/status", func(c *gin.Context) {
		var status struct {
			Status string
		}
		status.Status = "working"
		c.JSON(200, status)
	})
	router.Run("localhost:8080")
}

EOF
go get
cd ..

echo "Setting up React frontend with Vite..."
npm create vite@latest frontend -- --template react
cd frontend

npm install
cat <<EOF >vite.config.js
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true,
        secure: false,
      },
    },
  },
})
EOF
npm run build

cd ..

echo "Project $PROJECT_NAME initialized successfully!"
echo "To run the project:"
echo "cd $PROJECT_NAME/backend"
echo "go run main.go"
echo "View at http://localhost:8080"
