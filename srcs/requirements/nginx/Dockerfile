FROM	debian:bullseye

RUN		apt update && apt install -y \
		nginx \
		openssl && \
		rm -rf /var/lib/apt/lists*

RUN		mkdir -p /etc/ssl/private /etc/ssl/certs && \
		openssl req -x509 -nodes -days 10 -newkey rsa:2048 \
		-keyout /etc/ssl/private/private.key \
		-out /etc/ssl/certs/certif.crt \
		-subj "/C=MA/ST=Marrakech-Safi/L=BenGuerir/O=1337/OU=1337/CN=zoentifi.42.fr"

EXPOSE 443

COPY conf/default.conf /etc/nginx/conf.d/default.conf

CMD [ "nginx", "-g", "daemon off;" ]