from datetime import datetime
from sqlmodel import SQLModel, Field, Column, JSON, Text
from typing import Optional


class Conversation(SQLModel, table=True):
    __tablename__ = "conversations"

    id: str = Field(primary_key=True)
    title: str = Field(default="New Chat")
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)


class Message(SQLModel, table=True):
    __tablename__ = "messages"

    id: str = Field(primary_key=True)
    conversation_id: str = Field(foreign_key="conversations.id")
    role: str = Field()  # user, assistant, system
    content: str = Field(sa_type=Text)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Goal(SQLModel, table=True):
    __tablename__ = "goals"

    id: str = Field(primary_key=True)
    title: str = Field()
    description: str = Field(default="", sa_type=Text)
    status: str = Field(default="pending")  # pending, in_progress, completed, failed
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)


class Task(SQLModel, table=True):
    __tablename__ = "tasks"

    id: str = Field(primary_key=True)
    goal_id: str = Field(foreign_key="goals.id")
    parent_id: Optional[str] = Field(default=None, foreign_key="tasks.id")
    type: str = Field()
    title: str = Field()
    status: str = Field(default="pending")  # pending, running, completed, failed
    result: Optional[dict] = Field(default=None, sa_type=JSON)
    error: Optional[str] = Field(default=None)
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)


class MemoryEntry(SQLModel, table=True):
    __tablename__ = "memory_entries"

    id: str = Field(primary_key=True)
    type: str = Field()  # preference, document, research, site, task
    key: str = Field()
    content: dict = Field(sa_type=JSON)
    tags: list = Field(default=[], sa_type=JSON)
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)


class Workspace(SQLModel, table=True):
    __tablename__ = "workspaces"

    id: str = Field(primary_key=True)
    name: str = Field()
    icon: str = Field(default="explore")
    sort_order: int = Field(default=0)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Tab(SQLModel, table=True):
    __tablename__ = "tabs"

    id: str = Field(primary_key=True)
    workspace_id: str = Field(foreign_key="workspaces.id")
    url: str = Field(default="")
    title: str = Field(default="New Tab")
    favicon: Optional[str] = Field(default=None)
    position: int = Field(default=0)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class HistoryEntry(SQLModel, table=True):
    __tablename__ = "history"

    id: str = Field(primary_key=True)
    url: str = Field()
    title: str = Field(default="")
    visit_count: int = Field(default=1)
    last_visited_at: datetime = Field(default_factory=datetime.utcnow)
