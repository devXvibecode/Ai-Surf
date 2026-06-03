from pydantic import BaseModel


class ChatRequest(BaseModel):
    conversation_id: str
    message: str


class ChatResponse(BaseModel):
    response: str
    conversation_id: str


class MessageHistory(BaseModel):
    role: str
    content: str


class ChatStreamRequest(BaseModel):
    conversation_id: str
    message: str
    history: list[MessageHistory] = []
