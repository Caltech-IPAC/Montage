CPPFLAGS +=	-I. -I.. -I../../lib/include -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lcmd -lmtbl -ljson -lcoord -lwcs $(CFITSIO_LIBS) -lm

mMakeImg: mMakeImg.o montageMakeImg.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mMakeImg ../../bin

clean:
		rm -f mMakeImg *.o
