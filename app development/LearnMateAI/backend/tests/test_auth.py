import pytest
from httpx import AsyncClient

pytestmark = pytest.mark.asyncio


async def test_signup_successful(client: AsyncClient):
    """
    Verify user signup creates records and initialized profiles successfully.
    """
    signup_payload = {
        "email": "testuser@learnmate.ai",
        "password": "securepassword123",
        "full_name": "Test User",
    }
    response = await client.post("/api/v1/auth/signup", json=signup_payload)
    
    assert response.status_code == 201
    data = response.json()
    assert data["email"] == signup_payload["email"]
    assert data["full_name"] == signup_payload["full_name"]
    assert "id" in data
    assert data["profile"] is not None
    assert data["profile"]["current_level"] == "beginner"


async def test_signup_duplicate_email(client: AsyncClient):
    """
    Verify registering with an existing email returns HTTP 400.
    """
    signup_payload = {
        "email": "duplicate@learnmate.ai",
        "password": "securepassword123",
        "full_name": "Original User",
    }
    # First sign up
    response1 = await client.post("/api/v1/auth/signup", json=signup_payload)
    assert response1.status_code == 201
    
    # Second sign up
    response2 = await client.post("/api/v1/auth/signup", json=signup_payload)
    assert response2.status_code == 400
    assert "already exists" in response2.json()["error"]


async def test_login_successful(client: AsyncClient):
    """
    Verify valid credentials yield access tokens.
    """
    # 1. Sign up
    signup_payload = {
        "email": "login@learnmate.ai",
        "password": "mypassword123",
        "full_name": "Login User",
    }
    await client.post("/api/v1/auth/signup", json=signup_payload)
    
    # 2. Login
    login_payload = {
        "email": signup_payload["email"],
        "password": signup_payload["password"],
    }
    response = await client.post("/api/v1/auth/login", json=login_payload)
    
    assert response.status_code == 200
    data = response.json()
    assert "access_token" in data
    assert data["token_type"] == "bearer"
    assert "expires_in" in data


async def test_login_invalid_credentials(client: AsyncClient):
    """
    Verify incorrect credentials fail authentication with HTTP 400.
    """
    login_payload = {
        "email": "nonexistent@learnmate.ai",
        "password": "somepassword",
    }
    response = await client.post("/api/v1/auth/login", json=login_payload)
    assert response.status_code == 400
    assert "Incorrect email or password" in response.json()["error"]


async def test_get_me_profile_details(client: AsyncClient):
    """
    Verify token authentication retrieves profile details.
    """
    signup_payload = {
        "email": "me@learnmate.ai",
        "password": "mypassword123",
        "full_name": "My Account",
    }
    await client.post("/api/v1/auth/signup", json=signup_payload)
    
    # Login to acquire token
    login_payload = {"email": signup_payload["email"], "password": signup_payload["password"]}
    login_response = await client.post("/api/v1/auth/login", json=login_payload)
    token = login_response.json()["access_token"]
    
    # Query /me
    headers = {"Authorization": f"Bearer {token}"}
    me_response = await client.get("/api/v1/auth/me", headers=headers)
    
    assert me_response.status_code == 200
    data = me_response.json()
    assert data["email"] == signup_payload["email"]
    assert data["full_name"] == signup_payload["full_name"]


async def test_get_me_unauthorized(client: AsyncClient):
    """
    Verify accessing protected endpoints without a token returns HTTP 401.
    """
    response = await client.get("/api/v1/auth/me")
    assert response.status_code == 401
