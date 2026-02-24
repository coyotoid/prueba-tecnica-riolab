# # === 1. Login como admin (no necesita auth) ===
http POST localhost:3000/api/v1/session \
  email=admin@example.com password=password

ADMIN_TOKEN="pegar_token_aqui"

# === 2. Listar quizzes ===
http -A bearer -a $ADMIN_TOKEN localhost:3000/api/v1/quizzes

# === 3. Crear quiz ===
http -A bearer -a $ADMIN_TOKEN POST localhost:3000/api/v1/quizzes \
  title="API Demo Quiz" description="Created via API"

QUIZ_ID=5  # ajustar

# === 4. Agregar pregunta ===
http -A bearer -a $ADMIN_TOKEN POST localhost:3000/api/v1/quizzes/$QUIZ_ID/questions \
  body="What does HTTP stand for?" \
  correct_option:=0 \
  options_attributes:='[{"body":"HyperText Transfer Protocol"},{"body":"High Tech Programming"},{"body":"Home Tool Protocol"},{"body":"Hyper Transfer Process"}]'

# === 5. Publicar quiz ===
http -A bearer -a $ADMIN_TOKEN PATCH localhost:3000/api/v1/quizzes/$QUIZ_ID/publish

# === 6. Login como player ===
http POST localhost:3000/api/v1/session \
  email=player@example.com password=password123

PLAYER_TOKEN="pegar_token_aqui"

# === 7. Quizzes disponibles (solo published) ===
http -A bearer -a $PLAYER_TOKEN localhost:3000/api/v1/quizzes

# === 8. Ver quiz con preguntas ===
http -A bearer -a $PLAYER_TOKEN localhost:3000/api/v1/quizzes/$QUIZ_ID

# === 9. Iniciar intento ===
http -A bearer -a $PLAYER_TOKEN POST localhost:3000/api/v1/quizzes/$QUIZ_ID/attempts

ATTEMPT_ID=1  # ajustar

# === 10. Enviar respuestas ===
http -A bearer -a $PLAYER_TOKEN PATCH localhost:3000/api/v1/attempts/$ATTEMPT_ID/submit \
  answers:='{"QUESTION_ID":"OPTION_ID"}'

# === 11. Ver resultado ===
http -A bearer -a $PLAYER_TOKEN localhost:3000/api/v1/attempts/$ATTEMPT_ID

# === 12. Intentar modificar (debe fallar) ===
http -A bearer -a $PLAYER_TOKEN PATCH localhost:3000/api/v1/attempts/$ATTEMPT_ID/submit \
  answers:='{"QUESTION_ID":"OPTION_ID"}'

# === 13. Logout ===
http -A bearer -a $PLAYER_TOKEN DELETE localhost:3000/api/v1/session
