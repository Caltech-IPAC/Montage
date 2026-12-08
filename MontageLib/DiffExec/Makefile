CPPFLAGS +=	-I. -I.. -I../../lib/include -D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99 -fPIC
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs -lmtbl $(CFITSIO_LIBS) -lm

mDiffExec: mDiffExec.o montageDiffExec.o \
 ../Diff/montageDiff.o \
 ../util/checkHdr.o ../util/checkWCS.o ../util/filePath.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mDiffExec ../../bin

clean:
		rm -f mDiffExec *.o
