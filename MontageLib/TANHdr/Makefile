CPPFLAGS +=	-I. -I.. -I../../lib/include -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs -lmtbl $(CFITSIO_LIBS) -lm

mTANHdr: mTANHdr.o montageTANHdr.o \
  ../util/checkHdr.o ../util/checkWCS.o ../util/checkFile.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mTANHdr ../../bin

clean:
		rm -f mTANHdr *.o
