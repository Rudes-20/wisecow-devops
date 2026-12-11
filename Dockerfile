FROM ubuntu
RUN apt-get update && apt-get install -y fortune-mod cowsay netcat-openbsd
ENV PATH="/usr/games:${PATH}"
WORKDIR /app
COPY wisecow.sh .
RUN chmod +x wisecow.sh
CMD ["./wisecow.sh"]
