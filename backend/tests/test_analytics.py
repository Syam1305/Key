async def test_record_event(client, guest_token):
    resp = await client.post(
        "/api/v1/analytics/events",
        json={"name": "keyboard_opened", "properties": {"source": "toolbar"}},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 200
    assert resp.json() == {"recorded": True}


async def test_record_event_requires_a_name(client, guest_token):
    resp = await client.post(
        "/api/v1/analytics/events",
        json={"properties": {}},
        headers={"Authorization": f"Bearer {guest_token}"},
    )
    assert resp.status_code == 422