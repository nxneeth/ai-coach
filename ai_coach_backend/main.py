from fastapi import FastAPI
from pydantic import BaseModel
from fastapi.middleware.cors import CORSMiddleware

import os
from dotenv import load_dotenv
from groq import Groq

# updated env
load_dotenv()

# debug prints
print(f"Current Working Directory: {os.getcwd()}")
print(f"Is .env file here? {os.path.exists('.env')}")
print(f"API Key Found: {os.getenv('GROQ_API_KEY') is not None}")

app = FastAPI()

# Enable CORS for Flutter
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize Groq Client
client = Groq(api_key=os.getenv("GROQ_API_KEY"))

class ChatRequest(BaseModel):
    message: str

@app.post("/chat")
async def chat(req: ChatRequest):
    try:
        # Call GROQ AI
        chat_completion = client.chat.completions.create(
            messages=[
                {
                    "role": "system",
                    "content": "You are a motivating and helpful AI Self-Improvement Coach. Keep responses concise and actionable."
                },
                {
                    "role": "user",
                    "content": req.message,
                }
            ],
            model="llama-3.3-70b-versatile", # High-speed, high-quality model
        )
        
        ai_response = chat_completion.choices[0].message.content
        return {"reply": ai_response}
    
    except Exception as e:
        return {"reply": f"Coach is busy right now. (Error: {str(e)})"}