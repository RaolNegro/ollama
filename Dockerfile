FROM ollama/ollama:latest

COPY start.sh /start.sh
RUN chmod +x /start.sh

EXPOSE 8080

ENV OLLAMA_HOST=0.0.0.0
ENV OLLAMA_KEEP_ALIVE=24h
ENV OLLAMA_NUM_PARALLEL=1
ENV OLLAMA_MAX_LOADED_MODELS=1

CMD ["/start.sh"]
