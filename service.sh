#!/bin/sh
### BEGIN INIT INFO
# Provides:          nuthrower
# Required-Start:    $remote_fs $network
# Required-Stop:     $remote_fs $network
# Default-Start:     2 3 4 5
# Default-Stop:      0 1 6
# Short-Description: Nuthrower A&D competition runner
### END INIT INFO

PATH=/sbin:/usr/sbin:/bin:/usr/bin:/root/.nuthrower

DAEMON=/root/.nuthrower/bin/nu
APP=/root/.nuthrower/bin/nuthrower

PIDFILE=/run/nuthrower.pid
LOGDIR=/var/log/nuthrower
LOGFILE=$LOGDIR/console.log

. /lib/lsb/init-functions

prepare() {
	if [ "$(id -u)" -ne 0 ]; then
		log_failure_msg "Must run as root"
		return 1
	fi

	if [ ! -x "$DAEMON" ]; then
		log_failure_msg "Nushell not found: $DAEMON"
		return 1
	fi

	if [ ! -r "$APP" ]; then
		log_failure_msg "Script not found: $APP"
		return 1
	fi

	install -d -o root -g root -m 0700 "$LOGDIR"
	touch "$LOGFILE"
	chown root:root "$LOGFILE"
}

start_service() {
	prepare || return 1

	log_daemon_msg "Starting nuthrower as root"

	if start-stop-daemon \
		--start \
		--quiet \
		--oknodo \
		--background \
		--make-pidfile \
		--pidfile "$PIDFILE" \
		--exec "$DAEMON" \
		--startas /bin/sh -- \
		-c 'export HOME=/root; exec "$1" "$2" run --foreground >>"$3" 2>&1' \
		nuthrower "$DAEMON" "$APP" "$LOGFILE"; then
		log_end_msg 0
	else
		log_end_msg 1
		return 1
	fi
}

stop_service() {
	log_daemon_msg "Stopping nuthrower"

	if start-stop-daemon \
		--stop \
		--quiet \
		--oknodo \
		--retry=TERM/30/KILL/5 \
		--pidfile "$PIDFILE" \
		--exec "$DAEMON" \
		--remove-pidfile; then
		log_end_msg 0
	else
		log_end_msg 1
		return 1
	fi
}

status_service() {
	start-stop-daemon \
		--status \
		--pidfile "$PIDFILE" \
		--exec "$DAEMON"

	rc=$?

	case "$rc" in
	0)
		echo "nuthrower is running"
		;;
	1)
		echo "nuthrower is not running (stale PID file)"
		;;
	3)
		echo "nuthrower is not running"
		;;
	*)
		echo "Unable to determine nuthrower status"
		;;
	esac

	return "$rc"
}

case "${1:-}" in
start)
	start_service
	;;
stop)
	stop_service
	;;
restart | force-reload)
	stop_service || exit $?
	start_service
	;;
status)
	status_service
	;;
*)
	echo "Usage: $0 {start|stop|restart|status}"
	exit 2
	;;
esac
