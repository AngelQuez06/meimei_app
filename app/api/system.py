from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor

from fastapi import APIRouter, Request

from app.api.deps import ok

router = APIRouter(tags=["system"])


def _check_repo(repo) -> dict:
    try:
        return repo.health()
    except Exception as exc:
        return {"connected": False, "error": str(exc)}


@router.get("/health")
def health(request: Request):
    state = request.app.state
    with ThreadPoolExecutor(max_workers=2) as executor:
        f_oracle = executor.submit(_check_repo, state.oracle)
        f_neo4j = executor.submit(_check_repo, state.neo4j)
        result = {
            "oracle": f_oracle.result(),
            "neo4j": f_neo4j.result(),
        }
    return ok(result)
