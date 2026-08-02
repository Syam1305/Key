async def test_list_plans(client):
    resp = await client.get("/api/v1/subscription/plans")
    assert resp.status_code == 200
    ids = {p["id"] for p in resp.json()}
    assert {"free", "pro"} <= ids


async def test_status_for_guest(client, guest_token):
    resp = await client.get(
        "/api/v1/subscription/status",
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 200
    assert resp.json()["plan"] == "free"
    assert resp.json()["active"] is True