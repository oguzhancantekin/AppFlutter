  - Use case katmanı yok (repository direkt bloc'tan çağırılıyor)
    - CI/CD yok
      - flutter_dotenv paketi var ama kullanılmamış
  - Hardcoded API URL (lib/core/network/api_client.dart:18)
  hardcoded olmamalı api .env de olmalı