CC?=		cc
PKGS=		gtk+-3.0 xi xtst x11
CFLAGS+=	-O2 -Wall
QSK_CFLAGS!=	pkg-config --cflags ${PKGS}
QSK_LIBS!=	pkg-config --libs ${PKGS}
PROG=		QSKeyboard
PREFIX?=	/usr/local
OBJS=		src/main.o src/xsend.o src/altab.o src/hotkey.o src/touch.o \
		src/layout.o src/actions.o src/window.o \
		src/lang/lang.o src/lang/en.o src/lang/ru.o

${PROG}: ${OBJS}
	${CC} ${CFLAGS} -o ${PROG} ${OBJS} ${QSK_LIBS}

.c.o:
	${CC} ${CFLAGS} ${QSK_CFLAGS} -Isrc -c $< -o $@

${OBJS}: src/qsk.h

clean:
	rm -f ${PROG} ${OBJS}

install: ${PROG}
	install -d ${DESTDIR}${PREFIX}/bin ${DESTDIR}${PREFIX}/share/applications ${DESTDIR}${PREFIX}/share/doc/qskeyboard
	install -m 755 ${PROG} ${DESTDIR}${PREFIX}/bin/${PROG}
	install -m 644 packaging/qskeyboard.desktop ${DESTDIR}${PREFIX}/share/applications/qskeyboard.desktop
	install -m 644 LICENSE ${DESTDIR}${PREFIX}/share/doc/qskeyboard/LICENSE
