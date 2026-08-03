FROM	debian:bullseye

RUN		apt update && apt install -y \
		mariadb-server && \
		rm -rf /var/lib/apt/lists/*

COPY	tools/mariadb_sc.sh /usr/local/bin/mariadb.sh
RUN		chmod +x /usr/local/bin/mariadb.sh

COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

EXPOSE 3306

ENTRYPOINT [ "/usr/local/bin/mariadb.sh" ]