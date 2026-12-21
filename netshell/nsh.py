#!/usr/bin/env python3
"""Mac client for netsh on the cluster.
  nsh.py shell 'cmd'          run a command, print output, exit with its status
  nsh.py push LOCAL REMOTE    copy a file to the cluster
  nsh.py pull REMOTE LOCAL    copy a file from the cluster
Host: $NSH_HOST, else netshell/host. Port 2323."""
import os, socket, sys

HERE = os.path.dirname(os.path.abspath(__file__))


def conf(name, default=None):
    p = os.path.join(HERE, name)
    return open(p).read().strip() if os.path.exists(p) else default


def run(cmd, data=b"", out=sys.stdout.buffer):
    host = os.environ.get("NSH_HOST") or conf("host")
    s = socket.create_connection((host, 2323), timeout=15)
    s.sendall(conf("token").encode() + b"\n" + cmd.encode() + b"\n" + data)
    s.shutdown(socket.SHUT_WR)
    s.settimeout(None)
    try:
        while chunk := s.recv(65536):
            out.write(chunk)
    except ConnectionResetError:
        pass
    out.flush()


def main():
    a = sys.argv[1:]
    if a[:1] == ["shell"] and len(a) == 2:
        tail = bytearray()

        class W:  # strip the trailing exit-status marker
            def write(self, b):
                tail.extend(b)
                while len(tail) > 64:
                    sys.stdout.buffer.write(bytes(tail[:-64])); del tail[:-64]

            def flush(self): pass

        run("sh", f"(\n{a[1]}\n)\necho __RC=$?\n".encode(), out=W())  # script via stdin: multi-line ok
        text = tail.decode(errors="replace")
        body, _, rc = text.rpartition("__RC=")
        sys.stdout.write(body); sys.stdout.flush()
        sys.exit(int(rc.strip() or 1))
    if a[:1] == ["push"] and len(a) == 3:
        r = a[2]
        run(f"cat > '{r}.part' && mv '{r}.part' '{r}' && echo ok", open(a[1], "rb").read())
        return
    if a[:1] == ["pull"] and len(a) == 3:
        with open(a[2], "wb") as f:
            run(f"cat '{a[1]}' 2>/dev/null", out=f)
        return
    sys.exit(__doc__)


if __name__ == "__main__":
    main()
