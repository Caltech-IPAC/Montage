CPPFLAGS +=	-I. -I.. -I../../lib/include -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs $(CFITSIO_LIBS) -lcoord -lmtbl -lboundaries -lm

mHdr: mHdr.o montageHdr.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mHdr ../../bin

clean:
		rm -f mHdr *.o
