CPPFLAGS +=	-I. -I.. -I../../lib/include -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs -lmtbl -lpixbounds $(CFITSIO_LIBS) -lm

mFlatten: mFlatten.o montageFlatten.o \
  ../Fitplane/montageFitplane.o \
  ../Background/montageBackground.o \
  ../util/checkHdr.o ../util/checkWCS.o ../util/filePath.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mFlatten ../../bin

clean:
		rm -f mFlatten *.o
