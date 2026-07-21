// A API é servida pelo MESMO domínio do site, via CloudFront (/api/* -> ALB).
// Em produção o valor é "/api" (mesma origem, HTTPS, sem CORS/mixed content).
// Para rodar local contra o backend na 3000, troque para "http://localhost:3000".
window.API_URL = "/api";
