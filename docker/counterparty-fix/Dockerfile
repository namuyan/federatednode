FROM monaparty/counterparty-server:latest
RUN pip3 install -i https://pypi.org/simple bson==0.5.10
RUN pip3 install --no-deps --upgrade \
    "git+https://github.com/monaparty/python-altcoinlib@monaparty#egg=python-altcoinlib"
RUN pip3 freeze
