
# Sistema de Pagamento — Barbearia (Rails API)

Resumo do sistema

Este projeto é uma API em Ruby on Rails para gerenciar agendamentos e pagamentos de uma barbearia. Em poucas palavras, o sistema permite que clientes se cadastrem e autentiquem (Devise + JWT), criem agendamentos que geram um pagamento pendente (PaymentIntent via Stripe) e concluam o pagamento no frontend. O backend recebe webhooks do provedor de pagamentos, valida a assinatura, atualiza o status do pagamento e do agendamento de forma idempotente e confirma ou cancela o serviço conforme o resultado.

Principais responsabilidades do sistema:
- Autenticação de usuários com Devise + devise-jwt (API-only, tokens JWT).
- Criação de agendamentos (status inicial: pending_payment) e geração de PaymentIntents/checkout data para o frontend.
- Tratamento de webhooks do provedor (ex.: Stripe) com validação de assinatura e processamento idempotente (modelo de eventos/registro de webhook).
- Workers em background (Sidekiq) para tarefas recorrentes, ex.: cancelar agendamentos pendentes após timeout, enviar e-mails e processar tarefas demoradas.
- Envio de e-mails com ActionMailer (dev: letter_opener; produção: Mailgun/SendGrid via configuração).
- Testes automatizados com RSpec + FactoryBot cobrindo fluxos críticos: criação de agendamento, integração de pagamento, processamento de webhooks e workers.

O design privilegia segurança e idempotência: o sistema não armazena dados sensíveis de cartão, recomenda o uso de idempotency keys e uso de locks transacionais quando necessário para evitar dupla reserva de horários.


Pré-requisitos (local)
- Ruby 3.2.0 (recomendado) — use rbenv/asdf/rvm
- PostgreSQL
- Redis (para Sidekiq)
- Bundler
- (opcional) Docker para Postgres/Redis

Instalação local (passos resumidos)

1. Instale rbenv (opcional, recomendado) e Ruby 3.2.0

```bash
# deps (Debian/Ubuntu)
sudo apt update
sudo apt install -y build-essential libssl-dev libreadline-dev zlib1g-dev libsqlite3-dev libxml2-dev libxslt1-dev libffi-dev git curl

# instalar rbenv + ruby-build
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
cd ~/.rbenv && src/configure && make -C src
echo 'export PATH="$HOME/.rbenv/bin:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init - bash)"' >> ~/.bashrc
exec $SHELL
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
rbenv install 3.2.0
rbenv local 3.2.0
gem install bundler
```

2. Instale dependências do projeto e gems
```bash
bundle install
```

3. Configure variáveis de ambiente
- Crie um arquivo `.env` (não comitar) com as variáveis do `.env.example` e ajuste conforme seu ambiente.

Exemplo mínimo:
```
APP_HOST=localhost
APP_PORT=3000
DATABASE_URL=postgres://postgres:postgres@localhost:5432/sistena_pagamento_real_development
REDIS_URL=redis://localhost:6379/0
DEVISE_JWT_SECRET_KEY=your_jwt_secret
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
MAILER_DELIVERY_METHOD=letter_opener
QUEUE_ADAPTER=sidekiq
SIDEKIQ_WEB_USERNAME=admin
SIDEKIQ_WEB_PASSWORD=secret
```

4. Criar banco e rodar migrations
```bash
rails db:create
rails db:migrate
```

5. Rodar Sidekiq e servidor Rails (em terminais separados)
```bash
# iniciar redis se necessário (ou via docker)
# docker run --name redis -p 6379:6379 -d redis

bundle exec sidekiq
rails server
```

6. Rodar testes
```bash
RAILS_ENV=test rails db:create db:migrate
bundle exec rspec
```

Endpoints principais (quando rodar localmente)
- POST /users — registrar (retorna JWT)
- POST /users/sign_in — login (retorna JWT)
- POST /users/refresh — refresh de token
- POST /api/v1/appointments — criar agendamento (autenticado)
- POST /api/v1/webhooks/stripe — webhook (Stripe)
- GET /sidekiq — Sidekiq Web UI (protegido por HTTP Basic conforme `.env`)

E-mails e previews
- Em dev usamos `letter_opener` por padrão — e-mails enviados com `deliver_later` abrem no navegador.
- Mailer preview: http://localhost:3000/rails/mailers/appointment_mailer/confirmed_email

Boas práticas
- Nunca comite `.env` ou `config/master.key`/`credentials.yml.enc` para repositórios públicos.
- Use idempotency keys ao criar PaymentIntents no provedor de pagamentos.
- Para alta concorrência, proteja reservas com bloqueios DB (SELECT FOR UPDATE) ou advisory locks.

Problemas comuns
- Se o Rails não conectar ao Postgres, verifique se o serviço está rodando (`systemctl status postgresql`) ou use um container Docker.
- Se a versão do Ruby não bater, instale a versão correta com rbenv/asdf/rvm ou ajuste o `Gemfile`.

***
