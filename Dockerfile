# Imagem base leve do Python compatível com Django 5.2
FROM python:3.13-slim

# Garante suporte a UTF-8 (necessário para o pacote CaçadorDeFantasma) e logs sem buffer
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONUTF8=1 \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

WORKDIR /app

# Instala dependências Python e o servidor WSGI Gunicorn
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt gunicorn

# Copia o código da aplicação
COPY . .

# Cria usuário não-root para execução mais segura em container
RUN adduser --disabled-password --gecos "" appuser \
    && chown -R appuser:appuser /app
USER appuser

EXPOSE 8000

# Usa 1 worker com múltiplas threads para manter consistência do location_store em memória
CMD ["gunicorn", "CaçadorDeFantasma.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "1", "--threads", "4", "--access-logfile", "-", "--error-logfile", "-"]
