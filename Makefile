CC = clang
CFLAGS = -Wall -framework Foundation -framework ImageIO -framework AppKit -framework CoreGraphics

.PHONY: all clean

all: exr_parser

exr_parser: exr_parser.m
	$(CC) $(CFLAGS) -o $@ $<

clean:
	rm -f exr_parser
