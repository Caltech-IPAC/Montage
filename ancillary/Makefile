CPPFLAGS +=	-I../lib/include $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=gnu99
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../lib $(CFITSIO_LIBS) -lm

HPXcvt:	HPXcvt.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

HPXcvt.o: HPXcvt.c
	$(CC) $(CFLAGS) $(CPPFLAGS) -o $@ -c $^

install:
				cp HPXcvt ../bin

clean:
				rm -f HPXcvt *.o
