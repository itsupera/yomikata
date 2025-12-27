FROM python:3.11-bookworm

# switch to root user to use apt-get
USER root

# Install mecab and mecab-ipadic from Debian packages
RUN apt-get update && apt-get install -y \
  git curl file python3-poetry \
  mecab=0.996-14+b14 mecab-ipadic=2.7.0-20070801+main-3 mecab-ipadic-utf8=2.7.0-20070801+main-3 libmecab-dev=0.996-14+b14 \
  sudo \
  pandoc calibre \
  cmake build-essential \
  && rm -rf /var/lib/apt/lists/*

# NEologd
RUN git clone --depth 1 https://github.com/neologd/mecab-ipadic-neologd.git
RUN cd mecab-ipadic-neologd && ./bin/install-mecab-ipadic-neologd -n -a -y
RUN rm -rf mecab-ipadic-neologd

# Move config file from /etc/mecabrc (default install path on Debian) to what the program expects
# Setup MeCab to use mecab-ipadic-neologd dict by default
RUN cp /etc/mecabrc /usr/local/etc/mecabrc && \
  sed -i "s'^dicdir.*'dicdir = /usr/lib/x86_64-linux-gnu/mecab/dic/mecab-ipadic-neologd'g" /usr/local/etc/mecabrc

# Setup our dependencies
WORKDIR /workdir
ADD . .
RUN pip3 install -e .

# Download model artifacts (requires plac, tqdm, requests)
RUN pip3 install plac tqdm requests && python3 -m yomikata download

ENTRYPOINT ["python3"]
