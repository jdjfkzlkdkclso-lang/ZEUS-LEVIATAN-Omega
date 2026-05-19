from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import anthropic
import os

app = FastAPI(title="Claude API Wrapper")
client = anthropic.Anthropic(api_key=os.environ["ANTHROPIC_API_KEY"])

class MessageRequest(BaseModel):
    prompt: str
    model: str = "claude-sonnet-4-5"
    max_tokens: int = 1024
    system: str | None = None

@app.post("/message")
async def send_message(req: MessageRequest):
    try:
        kwargs = {
            "model": req.model,
            "max_tokens": req.max_tokens,
            "messages": [{"role": "user", "content": req.prompt}],
        }
        if req.system:
            kwargs["system"] = req.system

        response = client.messages.create(**kwargs)
        return {"response": response.content[0].text}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/models")
async def list_models():
    return {"models": ["claude-opus-4-5", "claude-sonnet-4-5", "claude-haiku-4-5-20251001"]}
