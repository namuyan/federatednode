FROM monaparty/counterblock:latest
RUN python3 -m pip install -i https://pypi.org/simple --no-deps \
    varint==1.0.2 base58==1.0.3 netaddr==0.7.19 multiaddr==0.0.9 ipfshttpclient==0.4.13 strict_rfc3339==0.7
RUN d=$(python3 -c "import os, ipfshttpclient; print(os.path.dirname(ipfshttpclient.__file__))") \
 && sed -i 's/^VERSION_MAXIMUM *= *"0.5.0"/VERSION_MAXIMUM   = "999.0.0"/' "$d/client/__init__.py" \
 && sed -i "s/method = 'head'/method = 'post'/; s/method = 'get'/method = 'post'/" "$d/http.py" \
 && grep -n VERSION_MAXIMUM "$d/client/__init__.py" \
 && grep -n "method = '" "$d/http.py"
RUN python3 -c "import six, multiaddr, ipfshttpclient; print('ok', ipfshttpclient.__version__)"
