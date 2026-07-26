# auth.md

## Agent Registration & Authentication Discovery

Welcome to **Gasofa**. This document describes how AI agents can discover, register, and authenticate with our APIs and services.

### Discovery Metadata Endpoints
- **OAuth Authorization Server Metadata:** `https://gasofa.tech/.well-known/oauth-authorization-server`
- **OpenID Connect Discovery:** `https://gasofa.tech/.well-known/openid-configuration`
- **OAuth Protected Resource Metadata:** `https://gasofa.tech/.well-known/oauth-protected-resource`

### Agent Registration & Provisioning
- **Registration URI:** `https://gasofa.tech/agent/register`
- **Claim URI:** `https://gasofa.tech/agent/claim`
- **Revocation URI:** `https://gasofa.tech/agent/revoke`
- **Supported Identity Types:** `anonymous`, `identity_assertion`
- **Supported Assertion Types:** `urn:ietf:params:oauth:token-type:id-jag`, `verified_email`
- **Supported Credential Types:** `bearer_token`

### API Access Scopes
- `api`: Access fuel prices, gas station location search, and pricing trends in Spain.
