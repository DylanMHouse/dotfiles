#!/usr/bin/env python3
"""
Log in to an F5 BIG-IP VPN that uses SAML/SSO (e.g. Microsoft Entra) in a
small browser window, then print the F5 session cookie on stdout so it can
be piped into:

    openconnect --protocol=f5 --cookie-on-stdin <server>

The browser profile is kept on disk (see --profile-dir), so ticking "Stay
signed in" at the identity provider skips the password on later runs.
Delete that directory to start from scratch.

Exit status: 0 on success (cookie printed), 1 if the window was closed.
"""
import argparse
import os
import sys
from urllib.parse import urlparse

from PyQt6 import sip
from PyQt6.QtCore import QTimer, QUrl
from PyQt6.QtWebEngineCore import QWebEnginePage, QWebEngineProfile
from PyQt6.QtWebEngineWidgets import QWebEngineView
from PyQt6.QtWidgets import QApplication

# A plain desktop-Chrome UA; some F5 portals reject "unsupported browsers".
USER_AGENT = (
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
)

# Pages that mean the session is being torn down, not established.
LOGOUT_PATHS = ("/vdesk/hangup.php3", "/my.logout.php3", "/vdesk/logout")


def log(msg):
    print(f"[f5-saml-login] {msg}", file=sys.stderr, flush=True)


class Page(QWebEnginePage):
    def __init__(self, login, profile, parent=None):
        super().__init__(profile, parent)
        self.login = login

    def acceptNavigationRequest(self, url, nav_type, is_main_frame):
        # The F5 webtop hands off to the official client via f5-vpn:// —
        # by then authentication is complete, so grab the cookie instead.
        if url.scheme().lower().startswith("f5-vpn"):
            self.login.debug(f"intercepted {url.scheme()}:// handoff")
            self.login.finish(force=True)
            return False
        return super().acceptNavigationRequest(url, nav_type, is_main_frame)


class Login:
    def __init__(self, server, profile_dir, verbose):
        if "://" not in server:
            server = "https://" + server
        self.start_url = server
        self.host = urlparse(server).hostname
        self.verbose = verbose
        self.cookies = {}
        self.path = ""
        self.done = False

        # Persistent profile so the identity provider's "Stay signed in"
        # cookie survives between runs. Only persistent cookies are saved:
        # F5's MRHSession/F5_ST are session cookies, so no stale VPN session
        # is carried over.
        self.profile = QWebEngineProfile("f5-saml-login")
        self.profile.setPersistentStoragePath(profile_dir)
        self.profile.setCachePath(os.path.join(profile_dir, "cache"))
        self.profile.setPersistentCookiesPolicy(
            QWebEngineProfile.PersistentCookiesPolicy.AllowPersistentCookies
        )
        self.profile.setHttpUserAgent(USER_AGENT)
        self.profile.cookieStore().cookieAdded.connect(self.on_cookie)

        self.view = QWebEngineView()
        self.page = Page(self, self.profile, self.view)
        self.view.setPage(self.page)
        self.page.urlChanged.connect(self.on_url)
        self.view.setWindowTitle(f"VPN login – {self.host}")
        self.view.resize(520, 740)
        self.view.load(QUrl(self.start_url))
        self.view.show()

    def debug(self, msg):
        if self.verbose:
            log(msg)

    def on_cookie(self, cookie):
        domain = cookie.domain().lstrip(".")
        if domain and not (self.host == domain or self.host.endswith("." + domain)):
            return
        name = bytes(cookie.name()).decode()
        if name in ("MRHSession", "F5_ST"):
            self.cookies[name] = bytes(cookie.value()).decode()
            self.debug(f"got cookie {name}")
            self.check()

    def on_url(self, url):
        self.debug(f"url: {url.toString()[:120]}")
        if url.host() == self.host:
            self.path = url.path()
            self.check()

    def check(self):
        # MRHSession is set (and reset) before login finishes; only trust it
        # once we've landed on the webtop (/vdesk/...) with both cookies.
        if (
            self.path.startswith("/vdesk/")
            and self.path not in LOGOUT_PATHS
            and "MRHSession" in self.cookies
            and "F5_ST" in self.cookies
        ):
            self.finish()

    def finish(self, force=False):
        if self.done:
            return
        if "MRHSession" not in self.cookies:
            if force:
                log("handoff seen but no MRHSession cookie yet; keep going")
            return
        parts = [f"MRHSession={self.cookies['MRHSession']}"]
        if "F5_ST" in self.cookies:
            parts.append(f"F5_ST={self.cookies['F5_ST']}")
        sys.stdout.write("; ".join(parts) + "\n")
        sys.stdout.flush()
        log("login complete")
        self.done = True
        # Don't let the webtop's unload/logout handlers run and invalidate
        # the session we just handed to openconnect. Discarding the page
        # tears it down without running them; then quit normally so the
        # profile flushes its cookies to disk. Discarding needs the page
        # hidden, and must not happen inside acceptNavigationRequest, so
        # defer it to the event loop.
        self.view.hide()
        QTimer.singleShot(0, self.discard_and_quit)

    def discard_and_quit(self):
        self.page.setLifecycleState(QWebEnginePage.LifecycleState.Discarded)
        if self.page.lifecycleState() != QWebEnginePage.LifecycleState.Discarded:
            # Couldn't discard safely: exit hard as a fallback. The session
            # is kept, but newly set login cookies may not be saved.
            self.debug("page discard refused; exiting without teardown")
            os._exit(0)
        QApplication.quit()


def main():
    ap = argparse.ArgumentParser(description=__doc__.strip().splitlines()[0])
    ap.add_argument("server", help="VPN server, e.g. remoteaccess.bham.ac.uk")
    ap.add_argument(
        "--profile-dir",
        default=os.path.join(
            os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share"),
            "bham_vpn",
        ),
        help="where the browser profile (cookies) is kept "
        "(default: $XDG_DATA_HOME/bham_vpn)",
    )
    ap.add_argument("-v", "--verbose", action="store_true")
    args = ap.parse_args()

    os.makedirs(args.profile_dir, mode=0o700, exist_ok=True)

    app = QApplication(sys.argv[:1])
    login = Login(args.server, args.profile_dir, args.verbose)
    app.exec()
    # Delete the view (and its page) before the profile, so the profile
    # shuts down cleanly and writes its cookies to disk.
    sip.delete(login.view)
    sip.delete(login.profile)
    if not login.done:
        log("window closed before login finished")
        sys.exit(1)
    sys.exit(0)


if __name__ == "__main__":
    main()
