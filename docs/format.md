# Hash and handle format

This file is a stub for decision D41.
The full layout stays in Design Spec v0.6.
This file does not copy the spec.

## Hash codes

- New data uses sha2-256. The multicodec code is `0x12`.
- The parser also accepts blake3. The multicodec code is `0x1e`.
- A PII-flagged name uses HMAC-SHA256. The private-use code is `0x300001`. D41 proposes this value.
- The digest length is 32 bytes.
- Reject the identity code `0x00`.

## Handle length

A sha2-256 multihash is 34 bytes. That is 56 base32 characters (computed in the spec).
An HMAC multihash uses a 3-byte varint for the private-use code. That is 36 bytes and 59 base32 characters (computed in the spec).

`docs/adr/D41-multihash-code-for-hmac.md` points here.

Source: Design Spec v0.6, decisions D3, D32, and D41.
