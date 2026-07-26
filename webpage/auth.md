# auth.md

## Agent Registration & Authentication Discovery

Welcome to **Gasofa**. This document describes how AI agents can discover, register, and authenticate with our APIs and services.

### OAuth 2.0 & OpenID Connect Endpoints
- **Authorization Server:** `https://gasofa.tech/.well-known/oauth-authorization-server`
- **OpenID Connect Discovery:** `https://gasofa.tech/.well-known/openid-configuration`
- **OAuth Protected Resource:** `https://gasofa.tech/.well-known/oauth-protected-resource`

### Agent Registration
- **Registration URI:** `https://gasofa.tech/agent/register`
- **Supported Identity Types:** `anonymous`, `identity_assertion`
- **Supported Credential Types:** `bearer_token`

### API Scopes
- `api`: Access fuel prices, gas station location search, and pricing trends in Spain.
