from fastapi import APIRouter, HTTPException

from ...core.ai.router import complete
from ...models.chat import ChatRequest, ChatResponse

router = APIRouter()


@router.post("/chat/completions", response_model=ChatResponse)
async def chat_completions(request: ChatRequest):
    try:
        response = await complete(
            prompt=request.message,
        )
        return ChatResponse(
            response=response,
            conversation_id=request.conversation_id,
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
