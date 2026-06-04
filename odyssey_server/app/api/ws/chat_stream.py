import json

from fastapi import APIRouter, WebSocket, WebSocketDisconnect

from ...core.ai.router import complete_stream
from ...models.chat import ChatStreamRequest

router = APIRouter()


@router.websocket("/ws/chat")
async def websocket_chat(websocket: WebSocket):
    await websocket.accept()
    try:
        data = await websocket.receive_text()
        request_data = json.loads(data)
        req = ChatStreamRequest(
            conversation_id=request_data.get("conversation_id", ""),
            message=request_data.get("message", ""),
            history=[
                {"role": m["role"], "content": m["content"]}
                for m in request_data.get("history", [])
            ],
        )

        history_list: list[dict[str, str]] = [
            {"role": m["role"], "content": m["content"]}
            for m in req.history
        ]

        async for chunk in complete_stream(
            prompt=req.message,
            history=history_list,
        ):
            await websocket.send_text(
                json.dumps({"type": "chunk", "content": chunk})
            )

        await websocket.send_text(
            json.dumps({"type": "done"})
        )

    except WebSocketDisconnect:
        pass
    except Exception as e:
        await websocket.send_text(
            json.dumps({"type": "error", "content": str(e)})
        )
    finally:
        try:
            await websocket.close()
        except Exception:
            pass
