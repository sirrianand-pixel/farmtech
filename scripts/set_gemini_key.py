"""Validate a Gemini API key without persisting or publishing it."""

import argparse

def test_gemini_key(api_key: str) -> bool:
    import requests

    url = f"https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key={api_key}"
    payload = {
        "contents": [{"parts": [{"text": "Hello! Confirm in 5 words that Gemini Vision API is working."}]}]
    }
    try:
        r = requests.post(url, json=payload, headers={"Content-Type": "application/json"}, timeout=15)
        if r.status_code == 200:
            data = r.json()
            reply = data.get("candidates", [{}])[0].get("content", {}).get("parts", [{}])[0].get("text", "").strip()
            print(f"[SUCCESS] Gemini API responded: \"{reply}\"")
            return True
        print(f"[ERROR] Gemini API returned HTTP {r.status_code}: {r.text}")
        return False
    except requests.RequestException as err:
        print(f"[ERROR] Network error testing Gemini API: {err}")
        return False


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Validate a Gemini API key. The key is never saved."
    )
    parser.add_argument("--key", required=True, help="Gemini API key to validate")
    args = parser.parse_args()
    return 0 if test_gemini_key(args.key.strip()) else 1

if __name__ == "__main__":
    raise SystemExit(main())
