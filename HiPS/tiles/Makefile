CPPFLAGS +=	-I. -I../../MontageLib -I../../lib/include \
		-D_LARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(CFITSIO_CFLAGS)
CFLAGS   +=	-std=c99
CFITSIO_LIBS ?= -lcfitsio
LIBS      =	-L../../lib -lwcs $(CFITSIO_LIBS) -lpixbounds -lm

all: mHiPSTiles

mHiPSTiles: mHiPSTiles.o
	$(CC) $(LDFLAGS) -o $@ $^ $(LIBS)

install:
		cp mHiPSTiles ../../bin
clean:
		rm -f mHiPSTiles *.o
