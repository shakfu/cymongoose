# cython: language_level=3, boundscheck=False, wraparound=False, cdivision=True
# distutils: language = c
"""
Cython bindings that expose a Python-friendly interface to the Mongoose
embedded networking library.
"""


from cpython.ref cimport PyObject, Py_INCREF, Py_DECREF
from cpython.bytes cimport PyBytes_FromStringAndSize
from cpython.unicode cimport PyUnicode_DecodeUTF8
from cpython.exc cimport PyErr_CheckSignals
from libc.stdint cimport uintptr_t, uint8_t, uint16_t, uint32_t, uint64_t
from libc.string cimport memset
from libc.stddef cimport size_t
from libc.stdlib cimport free, malloc
from libcpp cimport bool as cbool
from cython cimport sizeof

cdef extern from *:
    """
    #ifdef __APPLE__
    #include <machine/endian.h>
    #include <libkern/OSByteOrder.h>
    #define ntohs(x) OSSwapBigToHostInt16(x)
    #elif defined(_WIN32)
    #include <winsock2.h>
    #else
    #include <arpa/inet.h>
    #endif
    """
    uint16_t ntohs(uint16_t netshort) nogil

from .mongoose cimport (
    MG_EV_ERROR as C_MG_EV_ERROR,
    MG_EV_OPEN as C_MG_EV_OPEN,
    MG_EV_POLL as C_MG_EV_POLL,
    MG_EV_RESOLVE as C_MG_EV_RESOLVE,
    MG_EV_CONNECT as C_MG_EV_CONNECT,
    MG_EV_ACCEPT as C_MG_EV_ACCEPT,
    MG_EV_TLS_HS as C_MG_EV_TLS_HS,
    MG_EV_READ as C_MG_EV_READ,
    MG_EV_WRITE as C_MG_EV_WRITE,
    MG_EV_CLOSE as C_MG_EV_CLOSE,
    MG_EV_HTTP_HDRS as C_MG_EV_HTTP_HDRS,
    MG_EV_HTTP_MSG as C_MG_EV_HTTP_MSG,
    MG_EV_WS_OPEN as C_MG_EV_WS_OPEN,
    MG_EV_WS_MSG as C_MG_EV_WS_MSG,
    MG_EV_WS_CTL as C_MG_EV_WS_CTL,
    MG_EV_MQTT_CMD as C_MG_EV_MQTT_CMD,
    MG_EV_MQTT_MSG as C_MG_EV_MQTT_MSG,
    MG_EV_MQTT_OPEN as C_MG_EV_MQTT_OPEN,
    MG_EV_SNTP_TIME as C_MG_EV_SNTP_TIME,
    MG_EV_WAKEUP as C_MG_EV_WAKEUP,
    MG_EV_USER as C_MG_EV_USER,
    MG_MAX_HTTP_HEADERS,
    MG_LL_NONE as C_MG_LL_NONE,
    MG_LL_ERROR as C_MG_LL_ERROR,
    MG_LL_INFO as C_MG_LL_INFO,
    MG_LL_DEBUG as C_MG_LL_DEBUG,
    MG_LL_VERBOSE as C_MG_LL_VERBOSE,
    mg_log_level,
    mg_addr,
    mg_connection,
    mg_event_handler_t,
    mg_http_header,
    mg_http_listen,
    mg_http_message,
    mg_http_connect,
    mg_http_reply,
    mg_http_serve_dir,
    mg_http_serve_file,
    mg_http_serve_opts,
    mg_http_get_header,
    mg_http_get_var,
    mg_http_parse,
    mg_http_get_request_len,
    mg_http_printf_chunk,
    mg_http_write_chunk,
    mg_http_upload,
    mg_json_get,
    mg_json_get_tok,
    mg_json_get_num,
    mg_json_get_bool,
    mg_json_get_long,
    mg_json_get_str,
    mg_json_get_hex,
    mg_json_get_b64,
    mg_json_unescape,
    mg_json_next,
    mg_mgr,
    mg_mgr_init,
    mg_mgr_poll,
    mg_mgr_free,
    mg_listen,
    mg_connect,
    mg_send,
    mg_printf,
    mg_close_conn,
    mg_str,
    mg_str_n,
    mg_ws_message,
    mg_ws_connect,
    mg_ws_send,
    mg_ws_printf,
    mg_ws_upgrade,
    mg_tls_opts,
    mg_tls_init,
    mg_tls_free,
    mg_wakeup,
    mg_wakeup_init,
    mg_url_encode,
    mg_http_next_multipart,
    mg_http_part,
    mg_http_status,
    mg_http_get_header_var,
    mg_http_bauth,
    mg_error,
    mg_resolve,
    mg_resolve_cancel,
    mg_mqtt_opts,
    mg_mqtt_message,
    mg_mqtt_connect,
    mg_mqtt_listen,
    mg_mqtt_login,
    mg_mqtt_pub,
    mg_mqtt_sub,
    mg_mqtt_unsub,
    mg_mqtt_ping,
    mg_mqtt_pong,
    mg_mqtt_disconnect,
    mg_mqtt_prop,
    mg_mqtt_next_prop,
    MQTT_PROP_TYPE_BYTE as C_MQTT_PROP_TYPE_BYTE,
    MQTT_PROP_TYPE_STRING as C_MQTT_PROP_TYPE_STRING,
    MQTT_PROP_TYPE_STRING_PAIR as C_MQTT_PROP_TYPE_STRING_PAIR,
    MQTT_PROP_TYPE_BINARY_DATA as C_MQTT_PROP_TYPE_BINARY_DATA,
    MQTT_PROP_TYPE_VARIABLE_INT as C_MQTT_PROP_TYPE_VARIABLE_INT,
    MQTT_PROP_TYPE_INT as C_MQTT_PROP_TYPE_INT,
    MQTT_PROP_TYPE_SHORT as C_MQTT_PROP_TYPE_SHORT,
    mg_sntp_connect,
    mg_sntp_request,
    mg_sntp_parse,
    mg_timer,
    mg_timer_fn_t,
    mg_timer_add,
    mg_timer_free,
    mg_free,
    mg_iobuf,
    mg_iobuf_free,
    mg_pfn_t,
    mg_pfn_iobuf,
    mg_rpc,
    mg_rpc_req,
    mg_rpc_add,
    mg_rpc_del,
    mg_rpc_process,
    mg_rpc_ok,
    mg_rpc_err,
    mg_rpc_list,
    mg_url_port,
    mg_url_is_ssl,
    mg_url_host,
    mg_url_user,
    mg_url_pass,
    mg_url_uri,
    mg_match,
    mg_http_var,
    mg_md5_ctx,
    mg_md5_init,
    mg_md5_update,
    mg_md5_final,
    mg_sha1_ctx,
    mg_sha1_init,
    mg_sha1_update,
    mg_sha1_final,
    mg_sha256_ctx,
    mg_sha256_init,
    mg_sha256_update,
    mg_sha256_final,
    mg_sha256,
    mg_hmac_sha256,
    mg_base64_encode,
    mg_base64_decode,
    mg_random,
    mg_random_str,
    mg_crc32,
    mg_millis,
    mg_boot_timestamp_ms,
    MG_TIMER_ONCE,
    MG_TIMER_REPEAT,
    MG_TIMER_RUN_NOW,
    MG_TIMER_AUTODELETE,
    WEBSOCKET_OP_TEXT as C_WEBSOCKET_OP_TEXT,
    WEBSOCKET_OP_BINARY as C_WEBSOCKET_OP_BINARY,
    WEBSOCKET_OP_PING as C_WEBSOCKET_OP_PING,
    WEBSOCKET_OP_PONG as C_WEBSOCKET_OP_PONG,
)

import json as _json
import time as _time
import traceback
from typing import Optional

# Mongoose defaults to MG_LL_DEBUG (3), which floods stderr with C-level
# trace output.  Default to MG_LL_NONE for Python users; they can opt in
# with log_set(MG_LL_DEBUG) if needed.
mg_log_level = C_MG_LL_NONE

# mg_now() -- which mongoose 7.23 uses to check certificate notBefore/notAfter
# -- is mg_millis() (uptime) plus mg_boot_timestamp_ms, and the latter is zero
# until an SNTP sync.  Left at zero, every certificate reads as not yet valid,
# and mg_tls_init() silently dials time.google.com whenever a CA is supplied.
# Desktop hosts have a wall clock, so seed the offset from it at import.
mg_boot_timestamp_ms = <uint64_t> (<uint64_t> (_time.time() * 1000) - mg_millis())

__all__ = [
    "Manager",
    "Connection",
    "HttpMessage",
    "WsMessage",
    "MqttMessage",
    "TlsOpts",
    "Timer",
    "MG_EV_ERROR",
    "MG_EV_OPEN",
    "MG_EV_POLL",
    "MG_EV_RESOLVE",
    "MG_EV_CONNECT",
    "MG_EV_ACCEPT",
    "MG_EV_TLS_HS",
    "MG_EV_READ",
    "MG_EV_WRITE",
    "MG_EV_CLOSE",
    "MG_EV_HTTP_HDRS",
    "MG_EV_HTTP_MSG",
    "MG_EV_WS_OPEN",
    "MG_EV_WS_MSG",
    "MG_EV_WS_CTL",
    "MG_EV_MQTT_CMD",
    "MG_EV_MQTT_MSG",
    "MG_EV_MQTT_OPEN",
    "MG_EV_SNTP_TIME",
    "MG_EV_WAKEUP",
    "MG_EV_USER",
    "WEBSOCKET_OP_TEXT",
    "WEBSOCKET_OP_BINARY",
    "WEBSOCKET_OP_PING",
    "WEBSOCKET_OP_PONG",
    "json_get",
    "json_get_num",
    "json_get_bool",
    "json_get_long",
    "json_get_str",
    "Rpc",
    "RpcReq",
    "url_encode",
    "url_port",
    "url_host",
    "url_user",
    "url_pass",
    "url_uri",
    "url_is_ssl",
    "match",
    "http_parse_multipart",
    "event_name",
    "log_set",
    "log_get",
    "http_var",
    "sha256",
    "hmac_sha256",
    "sha1",
    "md5",
    "base64_encode",
    "base64_decode",
    "millis",
    "random_bytes",
    "random_str",
    "crc32",
    "MQTT_PROP_TYPE_BYTE",
    "MQTT_PROP_TYPE_STRING",
    "MQTT_PROP_TYPE_STRING_PAIR",
    "MQTT_PROP_TYPE_BINARY_DATA",
    "MQTT_PROP_TYPE_VARIABLE_INT",
    "MQTT_PROP_TYPE_INT",
    "MQTT_PROP_TYPE_SHORT",
    "MG_LL_NONE",
    "MG_LL_ERROR",
    "MG_LL_INFO",
    "MG_LL_DEBUG",
    "MG_LL_VERBOSE",
]

MG_EV_ERROR = C_MG_EV_ERROR
MG_EV_OPEN = C_MG_EV_OPEN
MG_EV_POLL = C_MG_EV_POLL
MG_EV_RESOLVE = C_MG_EV_RESOLVE
MG_EV_CONNECT = C_MG_EV_CONNECT
MG_EV_ACCEPT = C_MG_EV_ACCEPT
MG_EV_TLS_HS = C_MG_EV_TLS_HS
MG_EV_READ = C_MG_EV_READ
MG_EV_WRITE = C_MG_EV_WRITE
MG_EV_CLOSE = C_MG_EV_CLOSE
MG_EV_HTTP_HDRS = C_MG_EV_HTTP_HDRS
MG_EV_HTTP_MSG = C_MG_EV_HTTP_MSG
MG_EV_WS_OPEN = C_MG_EV_WS_OPEN
MG_EV_WS_MSG = C_MG_EV_WS_MSG
MG_EV_WS_CTL = C_MG_EV_WS_CTL
MG_EV_MQTT_CMD = C_MG_EV_MQTT_CMD
MG_EV_MQTT_MSG = C_MG_EV_MQTT_MSG
MG_EV_MQTT_OPEN = C_MG_EV_MQTT_OPEN
MG_EV_SNTP_TIME = C_MG_EV_SNTP_TIME
MG_EV_WAKEUP = C_MG_EV_WAKEUP
MG_EV_USER = C_MG_EV_USER

WEBSOCKET_OP_TEXT = C_WEBSOCKET_OP_TEXT
WEBSOCKET_OP_BINARY = C_WEBSOCKET_OP_BINARY
WEBSOCKET_OP_PING = C_WEBSOCKET_OP_PING
WEBSOCKET_OP_PONG = C_WEBSOCKET_OP_PONG

MG_LL_NONE = C_MG_LL_NONE
MG_LL_ERROR = C_MG_LL_ERROR
MG_LL_INFO = C_MG_LL_INFO
MG_LL_DEBUG = C_MG_LL_DEBUG
MG_LL_VERBOSE = C_MG_LL_VERBOSE

MQTT_PROP_TYPE_BYTE = C_MQTT_PROP_TYPE_BYTE
MQTT_PROP_TYPE_STRING = C_MQTT_PROP_TYPE_STRING
MQTT_PROP_TYPE_STRING_PAIR = C_MQTT_PROP_TYPE_STRING_PAIR
MQTT_PROP_TYPE_BINARY_DATA = C_MQTT_PROP_TYPE_BINARY_DATA
MQTT_PROP_TYPE_VARIABLE_INT = C_MQTT_PROP_TYPE_VARIABLE_INT
MQTT_PROP_TYPE_INT = C_MQTT_PROP_TYPE_INT
MQTT_PROP_TYPE_SHORT = C_MQTT_PROP_TYPE_SHORT

_EVENT_NAMES = {
    C_MG_EV_ERROR: "MG_EV_ERROR",
    C_MG_EV_OPEN: "MG_EV_OPEN",
    C_MG_EV_POLL: "MG_EV_POLL",
    C_MG_EV_RESOLVE: "MG_EV_RESOLVE",
    C_MG_EV_CONNECT: "MG_EV_CONNECT",
    C_MG_EV_ACCEPT: "MG_EV_ACCEPT",
    C_MG_EV_TLS_HS: "MG_EV_TLS_HS",
    C_MG_EV_READ: "MG_EV_READ",
    C_MG_EV_WRITE: "MG_EV_WRITE",
    C_MG_EV_CLOSE: "MG_EV_CLOSE",
    C_MG_EV_HTTP_HDRS: "MG_EV_HTTP_HDRS",
    C_MG_EV_HTTP_MSG: "MG_EV_HTTP_MSG",
    C_MG_EV_WS_OPEN: "MG_EV_WS_OPEN",
    C_MG_EV_WS_MSG: "MG_EV_WS_MSG",
    C_MG_EV_WS_CTL: "MG_EV_WS_CTL",
    C_MG_EV_MQTT_CMD: "MG_EV_MQTT_CMD",
    C_MG_EV_MQTT_MSG: "MG_EV_MQTT_MSG",
    C_MG_EV_MQTT_OPEN: "MG_EV_MQTT_OPEN",
    C_MG_EV_SNTP_TIME: "MG_EV_SNTP_TIME",
    C_MG_EV_WAKEUP: "MG_EV_WAKEUP",
    C_MG_EV_USER: "MG_EV_USER",
}


def event_name(int ev) -> str:
    """Return a human-readable name for an event constant.

    Args:
        ev: Event constant (e.g., MG_EV_HTTP_MSG)

    Returns:
        Name string (e.g., "MG_EV_HTTP_MSG") or "MG_EV_UNKNOWN(<value>)"
        for unrecognised values.
    """
    name = _EVENT_NAMES.get(ev)
    if name is not None:
        return name
    if ev >= C_MG_EV_USER:
        return f"MG_EV_USER+{ev - C_MG_EV_USER}"
    return f"MG_EV_UNKNOWN({ev})"


def _validate_header(str name, str value):
    """Reject header names/values containing CR, LF, or NUL."""
    if "\r" in name or "\n" in name or "\0" in name:
        raise ValueError(
            f"Header name contains illegal character (CR, LF, or NUL): {name!r}"
        )
    if "\r" in value or "\n" in value or "\0" in value:
        raise ValueError(
            f"Header value contains illegal character (CR, LF, or NUL): {value!r}"
        )


cdef inline bint _infer_http(str url):
    """Return True if the URL scheme implies HTTP protocol parsing."""
    cdef str lower = url[:8].lower()
    return (lower.startswith("http://") or lower.startswith("https://")
            or lower.startswith("ws://") or lower.startswith("wss://"))


cdef inline bytes _mg_str_to_bytes(mg_str value):
    """Return a bytes copy of an mg_str."""
    if value.buf == NULL or value.len == 0:
        return b""
    return PyBytes_FromStringAndSize(value.buf, value.len)


cdef inline str _mg_str_to_text(mg_str value):
    """Return a Unicode string, decoding with UTF-8 and surrogate escape."""
    if value.buf == NULL or value.len == 0:
        return ""
    return PyUnicode_DecodeUTF8(value.buf, value.len, "surrogateescape")


cdef class HttpMessage:
    """Lightweight view over a struct mg_http_message."""

    cdef mg_http_message *_msg

    cdef void _assign(self, mg_http_message *msg):
        self._msg = msg

    def __bool__(self) -> bool:
        return self._msg != NULL

    @property
    def method(self) -> str:
        return _mg_str_to_text(self._msg.method) if self._msg != NULL else ""

    @property
    def uri(self) -> str:
        return _mg_str_to_text(self._msg.uri) if self._msg != NULL else ""

    @property
    def query(self) -> str:
        return _mg_str_to_text(self._msg.query) if self._msg != NULL else ""

    @property
    def proto(self) -> str:
        return _mg_str_to_text(self._msg.proto) if self._msg != NULL else ""

    @property
    def body_bytes(self) -> bytes:
        return _mg_str_to_bytes(self._msg.body) if self._msg != NULL else b""

    @property
    def body_text(self) -> str:
        return _mg_str_to_text(self._msg.body) if self._msg != NULL else ""

    def header(self, name: str, default=None) -> Optional[str]:
        """Return a HTTP header value or default when not present."""
        if self._msg == NULL:
            return default
        cdef bytes lookup = name.encode("utf-8")
        cdef mg_str *result = mg_http_get_header(self._msg, lookup)
        if result == NULL:
            return default
        return _mg_str_to_text(result[0])

    def headers(self) -> list:
        """Return all HTTP headers as a list of (name, value) tuples."""
        if self._msg == NULL:
            return []
        cdef mg_http_header header
        cdef size_t idx
        result = []
        for idx in range(MG_MAX_HTTP_HEADERS):
            header = self._msg.headers[idx]
            if header.name.len == 0:
                break
            result.append((_mg_str_to_text(header.name), _mg_str_to_text(header.value)))
        return result

    def query_var(self, name: str) -> Optional[str]:
        """Extract a query string parameter.

        Raises ValueError if the decoded value exceeds 2048 bytes.
        """
        if self._msg == NULL:
            return None
        cdef bytes name_b = name.encode("utf-8")
        cdef char buffer[2048]
        cdef int rc = mg_http_get_var(&self._msg.query, name_b, buffer, sizeof(buffer))
        if rc == -3:
            raise ValueError(
                f"Query parameter '{name}' value exceeds 2048-byte buffer limit"
            )
        if rc <= 0:
            return None
        return buffer[:rc].decode("utf-8", "surrogateescape")

    def status(self) -> Optional[int]:
        """Return HTTP status code from response message.

        Returns:
            int: Status code (e.g., 200, 404) or None if not available
        """
        if self._msg == NULL:
            return None
        return mg_http_status(self._msg)

    def header_var(self, header_name: str, var_name: str) -> Optional[str]:
        """Parse a variable from a header value.

        Useful for parsing sub-values like charset from Content-Type header.
        Example: header_var("Content-Type", "charset") -> "utf-8"

        Args:
            header_name: Name of the header (e.g., "Content-Type")
            var_name: Name of the variable to extract (e.g., "charset")

        Returns:
            str: The variable value or None if not found
        """
        if self._msg == NULL:
            return None

        # Get the header value first
        cdef bytes header_name_b = header_name.encode("utf-8")
        cdef mg_str *header_value = mg_http_get_header(self._msg, header_name_b)
        if header_value == NULL:
            return None

        # Parse variable from header value
        cdef bytes var_name_b = var_name.encode("utf-8")
        cdef mg_str var_value_str = mg_http_get_header_var(header_value[0], mg_str_n(var_name_b, len(var_name_b)))

        if var_value_str.buf == NULL or var_value_str.len == 0:
            return None

        return _mg_str_to_text(var_value_str)


cdef class WsMessage:
    """View over an incoming WebSocket frame."""

    cdef mg_ws_message *_msg

    cdef void _assign(self, mg_ws_message *msg):
        self._msg = msg

    @property
    def data(self) -> bytes:
        return _mg_str_to_bytes(self._msg.data) if self._msg != NULL else b""

    @property
    def text(self) -> str:
        return _mg_str_to_text(self._msg.data) if self._msg != NULL else ""

    @property
    def flags(self) -> int:
        return self._msg.flags if self._msg != NULL else 0


cdef class MqttMessage:
    """View over an incoming MQTT message."""

    cdef mg_mqtt_message *_msg

    cdef void _assign(self, mg_mqtt_message *msg):
        self._msg = msg

    @property
    def topic(self) -> str:
        return _mg_str_to_text(self._msg.topic) if self._msg != NULL else ""

    @property
    def data(self) -> bytes:
        return _mg_str_to_bytes(self._msg.data) if self._msg != NULL else b""

    @property
    def text(self) -> str:
        return _mg_str_to_text(self._msg.data) if self._msg != NULL else ""

    @property
    def id(self) -> int:
        return self._msg.id if self._msg != NULL else 0

    @property
    def cmd(self) -> int:
        return self._msg.cmd if self._msg != NULL else 0

    @property
    def qos(self) -> int:
        return self._msg.qos if self._msg != NULL else 0

    @property
    def ack(self) -> int:
        return self._msg.ack if self._msg != NULL else 0

    def properties(self) -> list:
        """Iterate MQTT v5 properties on this message.

        Returns a list of dicts, each with keys:
            id: property identifier (uint8)
            iv: integer value (for byte/short/int/variable-int types)
            key: string key (only for user-property type)
            val: string value (for string/binary/user-property types)
        """
        if self._msg == NULL:
            return []
        cdef mg_mqtt_prop prop
        cdef size_t ofs = 0
        result = []
        while True:
            ofs = mg_mqtt_next_prop(self._msg, &prop, ofs)
            if ofs == 0:
                break
            entry = {
                "id": prop.id,
                "iv": prop.iv,
                "key": _mg_str_to_text(prop.key),
                "val": _mg_str_to_text(prop.val),
            }
            result.append(entry)
        return result


cdef class TlsOpts:
    """TLS configuration options for secure connections.

    Used to configure TLS/SSL settings for HTTPS, WSS, MQTTS, etc.
    """
    cdef public bytes ca
    cdef public bytes cert
    cdef public bytes key
    cdef public bytes name
    cdef public bint skip_verification

    def __init__(self, ca=None, cert=None, key=None, name=None, skip_verification=False):
        """Initialize TLS options.

        Args:
            ca: CA certificate (PEM format) as bytes or str
            cert: Client certificate (PEM format) as bytes or str
            key: Private key (PEM format) as bytes or str
            name: Server name for SNI (Server Name Indication)
            skip_verification: Skip certificate verification (INSECURE - dev only!)

        Example:
            # Server with custom certificate
            opts = TlsOpts(
                cert=open('server.crt', 'rb').read(),
                key=open('server.key', 'rb').read()
            )

            # Client with custom CA
            opts = TlsOpts(
                ca=open('ca.crt', 'rb').read(),
                name='example.com'
            )

            # Development only - skip verification
            opts = TlsOpts(skip_verification=True)
        """
        self.ca = ca.encode('utf-8') if isinstance(ca, str) else (ca if ca else b'')
        self.cert = cert.encode('utf-8') if isinstance(cert, str) else (cert if cert else b'')
        self.key = key.encode('utf-8') if isinstance(key, str) else (key if key else b'')
        self.name = name.encode('utf-8') if isinstance(name, str) else (name if name else b'')
        self.skip_verification = skip_verification


cdef class Connection:
    """Wrapper around mg_connection pointers."""

    cdef mg_connection *_conn
    cdef Manager _manager
    cdef object _handler
    cdef object _userdata

    def __cinit__(self):
        self._conn = NULL
        self._manager = None
        self._handler = None
        self._userdata = None

    cdef void _bind(self, Manager manager, mg_connection *conn, object handler):
        self._manager = manager
        self._conn = conn
        self._handler = handler

    cdef mg_connection *_ptr(self):
        if self._conn == NULL:
            raise RuntimeError("Connection has been closed")
        return self._conn

    @property
    def handler(self):
        return self._handler

    def set_handler(self, handler) -> None:
        """Assign a per-connection event handler.

        When called on a listener, future accepted child connections will
        inherit this handler automatically.
        """
        self._handler = handler
        if self._conn != NULL and self._conn.is_listening and self._manager is not None:
            if handler is not None:
                self._conn.fn_data = <void*><uintptr_t>self._conn.id
                self._manager._listener_handlers[<unsigned long>self._conn.id] = handler
            else:
                if self._conn.fn_data != NULL:
                    self._manager._listener_handlers.pop(
                        <unsigned long><uintptr_t>self._conn.fn_data, None
                    )
                    self._conn.fn_data = NULL

    @property
    def userdata(self):
        return self._userdata

    @userdata.setter
    def userdata(self, value):
        self._userdata = value

    @property
    def id(self) -> int:
        """Return connection ID."""
        return self._conn.id if self._conn != NULL else 0

    @property
    def is_listening(self) -> bool:
        return self._conn.is_listening != 0 if self._conn != NULL else False

    @property
    def is_closing(self) -> bool:
        return self._conn.is_closing != 0 if self._conn != NULL else True

    cdef _format_addr(self, mg_addr *addr):
        """Format an mg_addr as (ip_str, port, is_ipv6) tuple."""
        cdef uint16_t host_port = ntohs(addr.port)
        cdef bint is_ipv6 = addr.is_ip6

        if is_ipv6:
            parts = []
            for i in range(8):
                parts.append(f"{addr.addr.ip[i*2]:02x}{addr.addr.ip[i*2+1]:02x}")
            ip_str = ":".join(parts)
        else:
            ip_str = f"{addr.addr.ip[0]}.{addr.addr.ip[1]}.{addr.addr.ip[2]}.{addr.addr.ip[3]}"
        return (ip_str, host_port, bool(is_ipv6))

    @property
    def local_addr(self):
        """Return local address as (ip, port, is_ipv6) tuple."""
        if self._conn == NULL:
            return None
        return self._format_addr(&self._conn.loc)

    @property
    def remote_addr(self):
        """Return remote address as (ip, port, is_ipv6) tuple."""
        if self._conn == NULL:
            return None
        return self._format_addr(&self._conn.rem)

    def send(self, data) -> None:
        """Send raw bytes to the peer."""
        cdef bytes payload
        if isinstance(data, str):
            payload = (<str>data).encode("utf-8")
        else:
            payload = bytes(data)
        cdef const char *buf = payload
        cdef size_t length = len(payload)
        cdef mg_connection *conn = self._ptr()
        cdef bint result
        with nogil:
            result = mg_send(conn, buf, length)
        if not result:
            raise RuntimeError("mg_send failed")

    def reply(self, int status_code, body=b"", headers=None) -> None:
        """Send a HTTP reply (final response)."""
        if isinstance(body, str):
            body_bytes = body.encode("utf-8")
        else:
            body_bytes = bytes(body)
        if headers is None:
            header_lines = ["Content-Type: text/plain\r\n"]
        else:
            header_lines = []
            for k, v in headers.items():
                k_str = str(k)
                v_str = str(v)
                _validate_header(k_str, v_str)
                header_lines.append(f"{k_str}: {v_str}\r\n")
            if not any(k.lower() == "content-type" for k in headers):
                header_lines.insert(0, "Content-Type: text/plain\r\n")
        headers_bytes = "".join(header_lines).encode("utf-8")
        # Keep Python bytes objects alive during nogil C call - pointers reference their buffers
        cdef bytes headers_b = headers_bytes
        cdef bytes body_b = body_bytes
        cdef const char *headers_c = headers_b if headers_b else b""
        cdef const char *body_fmt_c = b"%s"
        cdef const char *body_c = body_b
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_http_reply(conn, status_code, headers_c, body_fmt_c, body_c)

    def reply_json(self, data, int status_code=200, headers=None) -> None:
        """Send a JSON HTTP reply.

        Serialises *data* with ``json.dumps``, sets ``Content-Type`` to
        ``application/json``, and sends the response.

        Args:
            data: Any JSON-serialisable Python object.
            status_code: HTTP status code (default 200).
            headers: Optional dict of extra headers.  A ``Content-Type``
                entry is added automatically and will override any
                user-supplied value.
        """
        import json as _json
        body = _json.dumps(data)
        if headers is None:
            merged = {"Content-Type": "application/json"}
        else:
            merged = dict(headers)
            merged["Content-Type"] = "application/json"
        self.reply(status_code, body, merged)

    def serve_dir(self, HttpMessage message, root_dir: str, extra_headers: str = "", mime_types: str = "", page404: str = "") -> None:
        """Serve files from a directory using Mongoose's built-in static handler.

        Directories without an index file are listed. Upload and delete are not enabled.
        """
        if message._msg == NULL:
            raise ValueError("HttpMessage is not valid for this event")
        cdef mg_http_serve_opts opts
        memset(&opts, 0, sizeof(mg_http_serve_opts))
        # Keep Python bytes objects alive - opts struct contains pointers to their buffers
        cdef bytes root_b = root_dir.encode("utf-8")
        opts.root_dir = root_b
        opts.enable_dir_listing = True  # 7.23 default on Unix/Win32; 7.24 made it opt-in
        cdef bytes extra_headers_b
        cdef bytes mime_types_b
        cdef bytes page404_b
        if extra_headers:
            extra_headers_b = extra_headers.encode("utf-8")
            opts.extra_headers = extra_headers_b
        if mime_types:
            mime_types_b = mime_types.encode("utf-8")
            opts.mime_types = mime_types_b
        if page404:
            page404_b = page404.encode("utf-8")
            opts.page404 = page404_b
        cdef mg_connection *conn = self._ptr()
        cdef mg_http_message *msg = message._msg
        with nogil:
            mg_http_serve_dir(conn, msg, &opts)

    def serve_file(self, HttpMessage message, path: str, extra_headers: str = "", mime_types: str = "") -> None:
        """Serve a single file using Mongoose's built-in static handler."""
        if message._msg == NULL:
            raise ValueError("HttpMessage is not valid for this event")
        cdef mg_http_serve_opts opts
        memset(&opts, 0, sizeof(mg_http_serve_opts))
        # Keep Python bytes objects alive - path_b and opts struct pointers reference their buffers
        cdef bytes path_b = path.encode("utf-8")
        cdef bytes extra_headers_b
        cdef bytes mime_types_b
        if extra_headers:
            extra_headers_b = extra_headers.encode("utf-8")
            opts.extra_headers = extra_headers_b
        if mime_types:
            mime_types_b = mime_types.encode("utf-8")
            opts.mime_types = mime_types_b
        cdef mg_connection *conn = self._ptr()
        cdef mg_http_message *msg = message._msg
        cdef const char *path_c = path_b
        with nogil:
            mg_http_serve_file(conn, msg, path_c, &opts)

    def ws_upgrade(self, HttpMessage message, extra_headers=None) -> None:
        """Upgrade HTTP connection to WebSocket.

        Args:
            message: The HttpMessage from MG_EV_HTTP_MSG event
            extra_headers: Optional dict of extra headers to send in upgrade response
        """
        if message._msg == NULL:
            raise ValueError("HttpMessage is not valid for this event")

        cdef const char *fmt = NULL
        cdef const char *headers_c = NULL
        cdef bytes headers_b
        if extra_headers:
            # Each header line must be terminated with \r\n so that
            # mg_send's final \r\n acts as the blank-line separator.
            for k, v in extra_headers.items():
                _validate_header(str(k), str(v))
            headers_str = "\r\n".join(f"{k}: {v}" for k, v in extra_headers.items()) + "\r\n"
            # Keep Python bytes object alive - headers_c pointer references its buffer
            headers_b = headers_str.encode("utf-8")
            headers_c = headers_b
            # Use "%s" so user-supplied text is never interpreted as a format string.
            fmt = "%s"

        cdef mg_connection *conn = self._ptr()
        cdef mg_http_message *msg = message._msg
        with nogil:
            mg_ws_upgrade(conn, msg, fmt, headers_c)

    def ws_send(self, data, op=WEBSOCKET_OP_TEXT) -> None:
        """Send a WebSocket frame."""
        if isinstance(data, str):
            payload = data.encode("utf-8")
        else:
            payload = bytes(data)
        cdef bytes payload_b = payload
        cdef const char *buf = payload_b
        cdef size_t length = len(payload_b)
        cdef mg_connection *conn = self._ptr()
        cdef int op_c = op
        with nogil:
            mg_ws_send(conn, buf, length, op_c)

    def mqtt_pub(self, topic: str, message, qos=0, retain=False) -> int:
        """Publish an MQTT message.

        Args:
            topic: MQTT topic
            message: Message payload (str or bytes)
            qos: Quality of service (0, 1, or 2)
            retain: Retain flag

        Returns:
            Message ID
        """
        cdef mg_mqtt_opts opts
        memset(&opts, 0, sizeof(mg_mqtt_opts))

        cdef bytes topic_b = topic.encode("utf-8")
        cdef bytes msg_b
        if isinstance(message, str):
            msg_b = message.encode("utf-8")
        else:
            msg_b = bytes(message)

        opts.topic = mg_str_n(topic_b, len(topic_b))
        opts.message = mg_str_n(msg_b, len(msg_b))
        opts.qos = qos
        opts.retain = retain

        cdef mg_connection *conn = self._ptr()
        cdef uint16_t msg_id
        with nogil:
            msg_id = mg_mqtt_pub(conn, &opts)
        return msg_id

    def mqtt_sub(self, topic: str, qos=0) -> None:
        """Subscribe to an MQTT topic.

        Args:
            topic: MQTT topic (can include wildcards)
            qos: Quality of service (0, 1, or 2)
        """
        cdef mg_mqtt_opts opts
        memset(&opts, 0, sizeof(mg_mqtt_opts))

        cdef bytes topic_b = topic.encode("utf-8")
        opts.topic = mg_str_n(topic_b, len(topic_b))
        opts.qos = qos

        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_mqtt_sub(conn, &opts)

    def mqtt_unsub(self, topic: str) -> None:
        """Unsubscribe from an MQTT topic.

        Args:
            topic: MQTT topic to unsubscribe from
        """
        cdef mg_mqtt_opts opts
        memset(&opts, 0, sizeof(mg_mqtt_opts))

        cdef bytes topic_b = topic.encode("utf-8")
        opts.topic = mg_str_n(topic_b, len(topic_b))

        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_mqtt_unsub(conn, &opts)

    def mqtt_ping(self) -> None:
        """Send MQTT ping."""
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_mqtt_ping(conn)

    def mqtt_pong(self) -> None:
        """Send MQTT pong."""
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_mqtt_pong(conn)

    def mqtt_disconnect(self) -> None:
        """Send MQTT disconnect message.

        Gracefully disconnects from MQTT broker by sending a DISCONNECT packet.
        """
        cdef mg_mqtt_opts opts
        memset(&opts, 0, sizeof(opts))
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_mqtt_disconnect(conn, &opts)

    def error(self, message: str) -> None:
        """Trigger an error event on this connection.

        Args:
            message: Error message
        """
        cdef bytes msg_b = message.encode("utf-8")
        cdef mg_connection *conn = self._ptr()
        cdef const char *msg_ptr = msg_b
        with nogil:
            mg_error(conn, b"%s", <char*>msg_ptr)

    @property
    def is_client(self) -> bool:
        """Return True if this is a client connection."""
        return self._conn.is_client != 0 if self._conn != NULL else False

    @property
    def is_tls(self) -> bool:
        """Return True if this connection uses TLS."""
        return self._conn.is_tls != 0 if self._conn != NULL else False

    @property
    def is_udp(self) -> bool:
        """Return True if this is a UDP connection."""
        return self._conn.is_udp != 0 if self._conn != NULL else False

    @property
    def is_websocket(self) -> bool:
        """Return True if this is a WebSocket connection."""
        return self._conn.is_websocket != 0 if self._conn != NULL else False

    @property
    def is_readable(self) -> bool:
        """Return True if connection has data to read."""
        return self._conn.is_readable != 0 if self._conn != NULL else False

    @property
    def is_writable(self) -> bool:
        """Return True if connection can be written to."""
        return self._conn.is_writable != 0 if self._conn != NULL else False

    @property
    def is_full(self) -> bool:
        """Return True if receive buffer is full (backpressure - stop reads)."""
        return self._conn.is_full != 0 if self._conn != NULL else False

    @property
    def is_draining(self) -> bool:
        """Return True if connection is draining (sending remaining data before close)."""
        return self._conn.is_draining != 0 if self._conn != NULL else False

    @property
    def recv_len(self) -> int:
        """Return number of bytes in receive buffer."""
        return self._conn.recv.len if self._conn != NULL else 0

    @property
    def send_len(self) -> int:
        """Return number of bytes in send buffer."""
        return self._conn.send.len if self._conn != NULL else 0

    @property
    def recv_size(self) -> int:
        """Return total allocated size of receive buffer."""
        return self._conn.recv.size if self._conn != NULL else 0

    @property
    def send_size(self) -> int:
        """Return total allocated size of send buffer."""
        return self._conn.send.size if self._conn != NULL else 0

    def recv_data(self, length: int = -1) -> bytes:
        """Read data from receive buffer without consuming it.

        Args:
            length: Number of bytes to read, or -1 for all

        Returns:
            bytes: Data from receive buffer
        """
        if self._conn == NULL:
            return b""
        cdef size_t read_len = self._conn.recv.len
        if length >= 0 and <size_t>length < read_len:
            read_len = <size_t>length
        if read_len == 0:
            return b""
        return (<char*>self._conn.recv.buf)[:read_len]

    def send_data(self, length: int = -1) -> bytes:
        """Read data from send buffer without consuming it.

        Args:
            length: Number of bytes to read, or -1 for all

        Returns:
            bytes: Data from send buffer
        """
        if self._conn == NULL:
            return b""
        cdef size_t read_len = self._conn.send.len
        if length >= 0 and <size_t>length < read_len:
            read_len = <size_t>length
        if read_len == 0:
            return b""
        return (<char*>self._conn.send.buf)[:read_len]

    def resolve(self, url: str) -> None:
        """Resolve a hostname asynchronously.

        Triggers MG_EV_RESOLVE event when DNS lookup completes.

        Args:
            url: URL to resolve (e.g., "google.com" or "tcp://example.com:80")
        """
        cdef bytes url_b = url.encode("utf-8")
        cdef const char *url_c = url_b
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_resolve(conn, url_c)

    def resolve_cancel(self) -> None:
        """Cancel an ongoing DNS resolution."""
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_resolve_cancel(conn)

    def http_basic_auth(self, username: str, password: str) -> None:
        """Send HTTP Basic Authentication credentials.

        Typically used on client connections to authenticate with a server.

        Args:
            username: Username for basic auth
            password: Password for basic auth
        """
        cdef bytes user_b = username.encode("utf-8")
        cdef bytes pass_b = password.encode("utf-8")
        cdef const char *user_c = user_b
        cdef const char *pass_c = pass_b
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_http_bauth(conn, user_c, pass_c)

    def sntp_request(self) -> None:
        """Send an SNTP time request.

        Use on a connection created with Manager.sntp_connect().
        Triggers MG_EV_SNTP_TIME event when response is received.
        """
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_sntp_request(conn)

    def http_chunk(self, data) -> None:
        """Send an HTTP chunked transfer encoding chunk.

        Used for streaming HTTP responses. Must call with empty data to end.

        Args:
            data: Chunk data (str or bytes). Empty to signal end of chunks.

        Example:
            def handler(conn, ev, data):
                if ev == MG_EV_HTTP_MSG:
                    # Start chunked response
                    conn.reply(200, "", headers={"Transfer-Encoding": "chunked"})
                    conn.http_chunk("First chunk\\n")
                    conn.http_chunk("Second chunk\\n")
                    conn.http_chunk("")  # End chunks
        """
        cdef bytes chunk_data
        if isinstance(data, str):
            chunk_data = data.encode("utf-8")
        else:
            chunk_data = bytes(data)

        cdef mg_connection *conn = self._ptr()
        cdef const char *buf_ptr
        cdef size_t buf_len

        if len(chunk_data) == 0:
            # Empty chunk signals end
            with nogil:
                mg_http_write_chunk(conn, NULL, 0)
        else:
            buf_ptr = chunk_data
            buf_len = len(chunk_data)
            with nogil:
                mg_http_write_chunk(conn, buf_ptr, buf_len)

    def http_sse(self, event_type: str, data: str) -> None:
        """Send Server-Sent Events (SSE) formatted message.

        SSE is used for real-time server push over HTTP. Must start with appropriate headers.

        Args:
            event_type: Event type name (e.g., "message", "update")
            data: Event data payload

        Example:
            def handler(conn, ev, data):
                if ev == MG_EV_HTTP_MSG:
                    # Start SSE stream
                    conn.reply(200, "", headers={
                        "Content-Type": "text/event-stream",
                        "Cache-Control": "no-cache"
                    })
                    conn.http_sse("message", "Hello from server")
                    conn.http_sse("update", "Status: OK")
        """
        cdef bytes event_b = event_type.encode("utf-8")
        cdef bytes data_b = data.encode("utf-8")
        # SSE format: "event: <type>\ndata: <data>\n\n"
        cdef bytes sse_msg = b"event: " + event_b + b"\ndata: " + data_b + b"\n\n"
        cdef mg_connection *conn = self._ptr()
        cdef const char *msg_ptr = sse_msg
        cdef size_t msg_len = len(sse_msg)
        with nogil:
            mg_http_write_chunk(conn, msg_ptr, msg_len)

    def close(self) -> None:
        """Immediately close the connection.

        For graceful shutdown, use drain() instead to let buffered data flush first.
        """
        cdef mg_connection *conn = self._conn
        if conn != NULL:
            with nogil:
                mg_close_conn(conn)

    def drain(self) -> None:
        """Mark connection for graceful closure.

        Sets is_draining=1, which tells Mongoose to:
        1. Stop reading from the socket
        2. Flush any buffered outgoing data
        3. Close the connection after send buffer is empty

        This is the recommended way to close connections from the server side,
        as it ensures response data is fully sent before closing.

        Example:
            def handler(conn, ev, data):
                if ev == MG_EV_HTTP_MSG:
                    conn.reply(200, b"Goodbye!")
                    conn.drain()  # Close after response is sent
        """
        cdef mg_connection *conn = self._conn
        if conn != NULL:
            conn.is_draining = 1

    def tls_init(self, TlsOpts opts) -> None:
        """Initialize TLS/SSL on this connection.

        Args:
            opts: TlsOpts object with certificate, key, CA, etc.

        Example:
            # HTTPS server with custom certificate
            opts = TlsOpts(
                cert=open('server.crt', 'rb').read(),
                key=open('server.key', 'rb').read()
            )
            listener = manager.listen("https://0.0.0.0:443")
            listener.tls_init(opts)

            # HTTPS client with custom CA
            opts = TlsOpts(ca=open('custom-ca.crt', 'rb').read())
            conn = manager.connect("https://example.com")
            conn.tls_init(opts)
        """
        cdef mg_tls_opts c_opts
        memset(&c_opts, 0, sizeof(c_opts))

        # Set certificate fields
        if len(opts.ca) > 0:
            c_opts.ca = mg_str_n(opts.ca, len(opts.ca))
        if len(opts.cert) > 0:
            c_opts.cert = mg_str_n(opts.cert, len(opts.cert))
        if len(opts.key) > 0:
            c_opts.key = mg_str_n(opts.key, len(opts.key))
        if len(opts.name) > 0:
            c_opts.name = mg_str_n(opts.name, len(opts.name))

        c_opts.skip_verification = 1 if opts.skip_verification else 0

        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_tls_init(conn, &c_opts)

    def tls_free(self) -> None:
        """Free TLS/SSL resources on this connection.

        Typically not needed as TLS is automatically freed when connection closes.
        """
        cdef mg_connection *conn = self._ptr()
        with nogil:
            mg_tls_free(conn)

    def __repr__(self):
        if self._conn == NULL:
            return "<Connection closed>"
        return f"<Connection id={self._conn.id} readable={bool(self._conn.is_readable)} writable={bool(self._conn.is_writable)}>"


cdef class Manager:
    """Manage Mongoose event loop and provide Python callbacks."""

    cdef mg_mgr _mgr
    cdef object _default_handler
    cdef object _error_handler
    cdef dict _connections
    cdef dict _listener_handlers
    cdef set _timers
    cdef list _cancel_queue
    cdef object _cancel_lock
    cdef int _poll_count
    cdef PyObject *_self_ref
    cdef bint _freed
    cdef unsigned long _wakeup_id

    def __cinit__(self, handler=None, enable_wakeup=False, error_handler=None):
        """Initialize event manager.

        Args:
            handler: Default event handler ``(conn, ev, data) -> None``
                for all connections.
            enable_wakeup: Enable wakeup support for multi-threaded
                scenarios.
            error_handler: Optional callback invoked when an event
                handler raises.  Signature: ``(exc: Exception) -> None``.
                Defaults to ``traceback.print_exc()``.
        """
        import threading as _threading
        self._default_handler = handler
        self._error_handler = error_handler
        self._connections = {}
        self._listener_handlers = {}
        self._timers = set()
        self._cancel_queue = []
        self._cancel_lock = _threading.Lock()
        self._poll_count = 0
        self._wakeup_id = 0
        self._self_ref = <PyObject*> self
        Py_INCREF(<object>self._self_ref)
        mg_mgr_init(&self._mgr)
        self._mgr.userdata = <void*> self
        self._freed = False
        if enable_wakeup:
            if not mg_wakeup_init(&self._mgr):
                raise RuntimeError("Failed to initialize wakeup support")
            # mg_wakeup_init prepends the wakeup pipe connection to
            # mgr->conns.  Capture its ID so callers can always
            # interrupt poll() via wakeup().
            if self._mgr.conns != NULL:
                self._wakeup_id = self._mgr.conns.id

    def __dealloc__(self):
        self._cleanup()
        if self._self_ref != NULL:
            Py_DECREF(<object>self._self_ref)
            self._self_ref = NULL

    cdef void _cleanup(self):
        """Shared cleanup used by both close() and __dealloc__.

        GIL serialises access to ``_freed`` and ``_poll_count``.  Setting
        ``_freed = True`` before releasing the GIL (which never happens
        in this method) ensures no new ``poll()`` can enter.
        """
        cdef Timer t
        if self._freed:
            return
        if self._poll_count > 0:
            raise RuntimeError(
                "Cannot close Manager while poll() is active. "
                "Stop all polling threads before calling close()."
            )
        self._freed = True
        # Now safe: _freed is True so no new poll() can enter.
        # Release the Py_INCREF on each live Timer before mg_mgr_free
        # destroys the C timer structs.
        for t in list(self._timers):
            t._timer = NULL
            t._callback = None
            t._manager = None
            Py_DECREF(t)
        self._timers.clear()
        with self._cancel_lock:
            self._cancel_queue.clear()
        mg_mgr_free(&self._mgr)
        self._connections.clear()
        self._listener_handlers.clear()
        self._mgr.userdata = NULL

    cdef void _drain_cancel_queue(self):
        """Process pending timer cancellations. Called at the top of poll()."""
        cdef list pending
        cdef Timer t
        with self._cancel_lock:
            if not self._cancel_queue:
                return
            pending = self._cancel_queue
            self._cancel_queue = []
        for t in pending:
            if t._timer == NULL:
                continue  # already cancelled or completed
            mg_timer_free(&self._mgr.timers, t._timer)
            mg_free(t._timer)
            t._timer = NULL
            t._callback = None
            self._timers.discard(t)
            t._manager = None
            Py_DECREF(t)

    cdef Connection _ensure_connection(self, mg_connection *conn):
        # _connections is keyed by the raw mg_connection* address cast to
        # uintptr_t.  If Mongoose frees a connection and later allocates a new
        # one at the same address, a stale entry could cause confusion.  This
        # is safe because _drop_connection (called on MG_EV_CLOSE) removes the
        # entry before the C struct is freed, and Mongoose's single-threaded
        # event loop guarantees MG_EV_CLOSE is fully processed before the
        # address can be recycled.
        cdef uintptr_t key = <uintptr_t> conn
        cdef Connection py_conn
        cdef unsigned long listener_id
        py_conn = self._connections.get(key, None)
        if py_conn is None:
            py_conn = Connection.__new__(Connection)
            # Check if this connection inherited fn_data from a listener
            handler = None
            if conn.fn_data != NULL:
                listener_id = <unsigned long><uintptr_t>conn.fn_data
                handler = self._listener_handlers.get(listener_id, None)
            py_conn._bind(self, conn, handler)
            self._connections[key] = py_conn
        elif py_conn._conn == NULL:
            py_conn._conn = conn
        return py_conn

    cdef void _drop_connection(self, mg_connection *conn):
        cdef uintptr_t key = <uintptr_t> conn
        cdef Connection py_conn
        # Clean up listener handler entry if this was a listener with fn_data
        if conn.is_listening and conn.fn_data != NULL:
            self._listener_handlers.pop(<unsigned long><uintptr_t>conn.fn_data, None)
        py_conn = self._connections.pop(key, None)
        if py_conn is not None:
            py_conn._conn = <mg_connection*>NULL

    cdef object _resolve_handler(self, Connection conn):
        if conn._handler is not None:
            return conn._handler
        return self._default_handler

    cdef bint _ev_has_data(self, int ev) noexcept:
        """Return True if *ev* can carry meaningful event data."""
        return (ev == MG_EV_HTTP_MSG or ev == MG_EV_HTTP_HDRS
                or ev == MG_EV_WS_OPEN or ev == MG_EV_WS_MSG
                or ev == MG_EV_MQTT_MSG or ev == MG_EV_MQTT_CMD
                or ev == MG_EV_MQTT_OPEN
                or ev == MG_EV_ERROR or ev == MG_EV_WAKEUP
                or ev == C_MG_EV_SNTP_TIME)

    cdef object _wrap_event_data(self, int ev, void *ev_data):
        cdef HttpMessage view
        cdef WsMessage ws
        cdef MqttMessage mqtt
        cdef mg_str *wakeup_data
        if ev == MG_EV_HTTP_MSG or ev == MG_EV_HTTP_HDRS or ev == MG_EV_WS_OPEN:
            if ev_data != NULL:
                view = HttpMessage.__new__(HttpMessage)
                view._assign(<mg_http_message*> ev_data)
                return view
            return None
        elif ev == MG_EV_WS_MSG:
            if ev_data != NULL:
                ws = WsMessage.__new__(WsMessage)
                ws._assign(<mg_ws_message*> ev_data)
                return ws
            return None
        elif ev == MG_EV_MQTT_MSG or ev == MG_EV_MQTT_CMD:
            if ev_data != NULL:
                mqtt = MqttMessage.__new__(MqttMessage)
                mqtt._assign(<mg_mqtt_message*> ev_data)
                return mqtt
            return None
        elif ev == MG_EV_MQTT_OPEN and ev_data != NULL:
            # MQTT_OPEN provides a pointer to connection status code
            return (<int*> ev_data)[0]
        elif ev == MG_EV_ERROR and ev_data != NULL:
            return (<char*> ev_data).decode("utf-8", "ignore")
        elif ev == MG_EV_WAKEUP and ev_data != NULL:
            wakeup_data = <mg_str*> ev_data
            return _mg_str_to_bytes(wakeup_data[0])
        elif ev == C_MG_EV_SNTP_TIME and ev_data != NULL:
            # SNTP provides uint64_t* epoch milliseconds
            return (<uint64_t*> ev_data)[0]
        return None

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        self.close()
        return False

    @property
    def connections(self) -> tuple:
        """Return a snapshot of all active connections.

        Returns a tuple (immutable) of Connection objects.  Useful for
        broadcast patterns such as sending a message to every connected
        WebSocket client.

        The snapshot is taken at call time; connections that open or close
        after the call are not reflected.
        """
        return tuple(self._connections.values())

    @property
    def wakeup_id(self) -> int:
        """Connection ID of the internal wakeup pipe, or 0 if wakeup is not enabled."""
        return self._wakeup_id

    def poll(self, int timeout_ms=0) -> None:
        """Drive the event loop once.

        Not thread-safe: do not call ``poll()`` concurrently from multiple
        threads.  ``close()`` will raise if ``poll()`` is active on another
        thread.

        The GIL serialises all access to ``_poll_count`` and ``_freed``.
        During the ``with nogil:`` block, ``_poll_count > 0`` prevents
        ``close()`` from freeing the manager.
        """
        if self._poll_count > 0:
            raise RuntimeError(
                "poll() is not reentrant and must not be called concurrently. "
                "Use AsyncManager for multi-threaded access."
            )
        self._poll_count += 1
        try:
            if self._freed:
                raise RuntimeError("Manager has been freed")
            self._drain_cancel_queue()
            with nogil:
                mg_mgr_poll(&self._mgr, timeout_ms)
        finally:
            self._poll_count -= 1
        # Check for pending signals (e.g., KeyboardInterrupt from Ctrl+C)
        if PyErr_CheckSignals() < 0:
            pass

    def listen(self, url: str, handler=None, *, http=None) -> Connection:
        """Listen on a URL; handler is optional per-listener override.

        When a handler is provided, accepted child connections automatically
        inherit it (via mongoose's fn_data copy on accept).

        The ``http`` flag is inferred from the URL scheme when not provided
        explicitly: ``http://``, ``https://``, ``ws://``, ``wss://`` all
        enable HTTP protocol parsing.  Pass ``http=False`` to override.

        To listen on an OS-assigned port, pass port 0 and read the actual
        port from the returned connection::

            listener = mgr.listen("http://0.0.0.0:0")
            port = listener.local_addr[1]
        """
        cdef bytes url_b = url.encode("utf-8")
        cdef mg_connection *conn
        cdef bint use_http = _infer_http(url) if http is None else bool(http)
        if use_http:
            conn = mg_http_listen(&self._mgr, url_b, _event_bridge, NULL)
        else:
            conn = mg_listen(&self._mgr, url_b, _event_bridge, NULL)
        if conn == NULL:
            raise RuntimeError(f"Failed to listen on '{url}'")
        py_conn = self._ensure_connection(conn)
        py_conn._handler = handler
        if handler is not None:
            conn.fn_data = <void*><uintptr_t>conn.id
            self._listener_handlers[<unsigned long>conn.id] = handler
        return py_conn

    def connect(self, url: str, handler=None, *, http=None) -> Connection:
        """Create an outbound connection and return immediately.

        The ``http`` flag is inferred from the URL scheme when not provided
        explicitly: ``http://``, ``https://``, ``ws://``, ``wss://`` all
        enable HTTP protocol parsing.  Pass ``http=False`` to override.
        """
        cdef bytes url_b = url.encode("utf-8")
        cdef mg_connection *conn
        cdef bint use_http = _infer_http(url) if http is None else bool(http)
        if use_http:
            conn = mg_http_connect(&self._mgr, url_b, _event_bridge, NULL)
        else:
            conn = mg_connect(&self._mgr, url_b, _event_bridge, NULL)
        if conn == NULL:
            raise RuntimeError(f"Failed to connect to '{url}'")
        py_conn = self._ensure_connection(conn)
        py_conn._handler = handler
        return py_conn

    def ws_connect(self, url: str, handler=None) -> Connection:
        """Create an outbound WebSocket connection.

        Connects and automatically sends the WebSocket upgrade handshake.
        The handler will receive MG_EV_WS_OPEN when the handshake completes,
        then MG_EV_WS_MSG for incoming frames.

        Args:
            url: WebSocket URL (e.g., 'ws://example.com/ws', 'wss://example.com/ws')
            handler: Optional per-connection handler (overrides default)

        Returns:
            Connection object

        Raises:
            RuntimeError: If failed to connect
        """
        cdef bytes url_b = url.encode("utf-8")
        cdef mg_connection *conn = mg_ws_connect(&self._mgr, url_b, _event_bridge, NULL, NULL)
        if conn == NULL:
            raise RuntimeError(f"Failed to create WebSocket connection to '{url}'")
        py_conn = self._ensure_connection(conn)
        py_conn._handler = handler
        return py_conn

    def mqtt_connect(self, url: str, handler=None, client_id="", username="", password="", clean_session=True, keepalive=60) -> Connection:
        """Connect to an MQTT broker.

        Args:
            url: Broker URL (e.g., 'mqtt://broker.hivemq.com:1883')
            handler: Event handler callback
            client_id: MQTT client ID (autogenerated if empty)
            username: MQTT username (optional)
            password: MQTT password (optional)
            clean_session: Clean session flag
            keepalive: Keep-alive interval in seconds

        Returns:
            Connection object
        """
        cdef mg_mqtt_opts opts
        memset(&opts, 0, sizeof(mg_mqtt_opts))

        cdef bytes client_id_b = client_id.encode("utf-8") if client_id else b""
        cdef bytes user_b = username.encode("utf-8") if username else b""
        cdef bytes pass_b = password.encode("utf-8") if password else b""

        if client_id_b:
            opts.client_id = mg_str_n(client_id_b, len(client_id_b))
        if user_b:
            opts.user = mg_str_n(user_b, len(user_b))
        if pass_b:
            opts.password = mg_str_n(pass_b, len(pass_b))

        opts.clean = clean_session
        opts.keepalive = keepalive
        opts.version = 4  # MQTT 3.1.1

        cdef bytes url_b = url.encode("utf-8")
        cdef mg_connection *conn = mg_mqtt_connect(&self._mgr, url_b, &opts, _event_bridge, NULL)
        if conn == NULL:
            raise RuntimeError(f"Failed to connect to MQTT broker '{url}'")

        py_conn = self._ensure_connection(conn)
        py_conn._handler = handler
        return py_conn

    def mqtt_listen(self, url: str, handler=None) -> Connection:
        """Listen for MQTT connections (broker mode).

        When a handler is provided, accepted child connections automatically
        inherit it (via mongoose's fn_data copy on accept).

        Args:
            url: Listen URL (e.g., 'mqtt://0.0.0.0:1883')
            handler: Event handler callback

        Returns:
            Listener connection object
        """
        cdef bytes url_b = url.encode("utf-8")
        cdef mg_connection *conn = mg_mqtt_listen(&self._mgr, url_b, _event_bridge, NULL)
        if conn == NULL:
            raise RuntimeError(f"Failed to listen for MQTT on '{url}'")

        py_conn = self._ensure_connection(conn)
        py_conn._handler = handler
        if handler is not None:
            conn.fn_data = <void*><uintptr_t>conn.id
            self._listener_handlers[<unsigned long>conn.id] = handler
        return py_conn

    def sntp_connect(self, url: str, handler=None) -> Connection:
        """Connect to an SNTP (time) server.

        Triggers MG_EV_SNTP_TIME event when time is received.

        Args:
            url: SNTP server URL (e.g., 'udp://time.google.com:123')
            handler: Event handler callback

        Returns:
            Connection object

        Example:
            def time_handler(conn, ev, data):
                if ev == MG_EV_SNTP_TIME:
                    # data is uint64_t epoch milliseconds
                    print(f"Time: {data} ms since epoch")

            conn = manager.sntp_connect("udp://time.google.com:123", time_handler)
            conn.sntp_request()  # Request time
        """
        cdef bytes url_b = url.encode("utf-8")
        cdef mg_connection *conn = mg_sntp_connect(&self._mgr, url_b, _event_bridge, NULL)
        if conn == NULL:
            raise RuntimeError(f"Failed to connect to SNTP server '{url}'")

        py_conn = self._ensure_connection(conn)
        py_conn._handler = handler
        return py_conn

    def wakeup(self, connection_id: int, data: bytes = b"") -> bool:
        """Send a wakeup notification to a specific connection (thread-safe).

        Args:
            connection_id: The connection ID to wake up
            data: Optional data payload (delivered via MG_EV_WAKEUP event)

        Returns:
            True if wakeup was sent successfully

        Thread-safe: ``wakeup()`` writes to an internal pipe and can be
        called from any thread while ``poll()`` is running.
        """
        if self._freed:
            raise RuntimeError("Manager has been freed")
        cdef bytes data_b = data
        cdef const void *buf = <const void*><char*>data_b if len(data_b) > 0 else NULL
        cdef size_t len_data = len(data_b)
        cdef unsigned long conn_id = <unsigned long>connection_id
        cdef bint result
        with nogil:
            result = mg_wakeup(&self._mgr, conn_id, buf, len_data)
        return result

    def timer_add(self, milliseconds: int, callback, *, repeat=False, run_now=False) -> Timer:
        """Add a timer that calls a Python callback periodically.

        Args:
            milliseconds: Timer interval in milliseconds
            callback: Python callable (takes no arguments)
            repeat: If True, timer repeats; if False, runs once
            run_now: If True, callback is called immediately

        Returns:
            Timer object. The manager keeps a reference internally, so it is
            safe (though not recommended) to discard the return value. To stop
            a repeating timer early, call ``timer.cancel()``.

        Example:
            def heartbeat():
                print("ping")

            timer = manager.timer_add(1000, heartbeat, repeat=True)
            # later:
            timer.cancel()
        """
        if self._freed:
            raise RuntimeError("Manager has been freed")

        cdef unsigned flags = MG_TIMER_AUTODELETE
        if repeat:
            flags |= MG_TIMER_REPEAT
        if run_now:
            flags |= MG_TIMER_RUN_NOW

        # Create Timer wrapper
        cdef Timer timer = Timer.__new__(Timer)
        timer._callback = callback
        timer._manager = self

        # Pass the Timer object itself as the C callback arg so
        # _timer_callback can route through it and clean up the
        # registry entry when a one-shot timer auto-deletes.
        Py_INCREF(timer)

        # Add timer with callback bridge
        cdef mg_timer *timer_ptr = mg_timer_add(
            &self._mgr,
            <uint64_t>milliseconds,
            flags,
            _timer_callback,
            <void*><PyObject*>timer
        )

        if timer_ptr == NULL:
            Py_DECREF(timer)
            raise RuntimeError("Failed to add timer")

        timer._timer = timer_ptr
        self._timers.add(timer)

        return timer

    def run(self, int poll_ms=100) -> None:
        """Run the event loop, blocking until SIGINT or SIGTERM.

        Installs signal handlers for graceful shutdown, runs the poll loop,
        and calls close() when done. Original signal handlers are restored.

        Args:
            poll_ms: Poll timeout in milliseconds (default: 100)
        """
        import signal as _signal

        stop = False

        def _stop_handler(sig, frame):
            nonlocal stop
            stop = True

        old_int = _signal.signal(_signal.SIGINT, _stop_handler)
        old_term = _signal.signal(_signal.SIGTERM, _stop_handler)
        try:
            while not stop:
                self.poll(poll_ms)
        finally:
            _signal.signal(_signal.SIGINT, old_int)
            _signal.signal(_signal.SIGTERM, old_term)
            self.close()

    def close(self) -> None:
        """Free the underlying manager and release resources."""
        self._cleanup()


cdef void _event_bridge(mg_connection *conn, int ev, void *ev_data) noexcept with gil:
    """Global callback that routes events back into Python."""
    cdef Manager manager
    cdef PyObject *manager_obj = NULL
    cdef Connection py_conn
    if conn.mgr == NULL:
        return
    manager_obj = <PyObject*> conn.mgr.userdata
    if manager_obj == NULL:
        return
    manager = <Manager> manager_obj
    py_conn = manager._ensure_connection(conn)
    handler = manager._resolve_handler(py_conn)
    # Skip _wrap_event_data for events that never carry data (POLL, WRITE,
    # OPEN, CLOSE, ACCEPT, CONNECT, READ, TLS_HS, RESOLVE, WS_CTL).
    cdef bint has_data = manager._ev_has_data(ev)
    payload = manager._wrap_event_data(ev, ev_data) if has_data else None
    if handler is not None:
        try:
            handler(py_conn, ev, payload)
        except Exception as exc:
            if manager._error_handler is not None:
                try:
                    manager._error_handler(exc)
                except Exception:
                    traceback.print_exc()
            else:
                traceback.print_exc()
    # Invalidate message views so stored references cannot dereference freed C memory
    if has_data and payload is not None:
        if isinstance(payload, HttpMessage):
            (<HttpMessage>payload)._msg = NULL
        elif isinstance(payload, WsMessage):
            (<WsMessage>payload)._msg = NULL
        elif isinstance(payload, MqttMessage):
            (<MqttMessage>payload)._msg = NULL
    # Always clean up connection on close, even if no handler
    if ev == MG_EV_CLOSE:
        manager._drop_connection(conn)


# JSON utilities
def json_get(data, path: str) -> Optional[str]:
    """Extract a value from JSON by path (e.g., '$.user.name').

    Args:
        data: JSON string or bytes
        path: JSON path (e.g., '$.items[0].id')

    Returns:
        String value at path, or None if not found
    """
    cdef bytes json_b
    if isinstance(data, str):
        json_b = data.encode("utf-8")
    else:
        json_b = bytes(data)
    cdef bytes path_b = path.encode("utf-8")
    cdef mg_str json_str = mg_str_n(json_b, len(json_b))
    cdef mg_str result = mg_json_get_tok(json_str, path_b)
    if result.buf == NULL:
        return None
    return _mg_str_to_text(result)


def json_get_num(data, path: str, default=None):
    """Extract a numeric value from JSON by path.

    Args:
        data: JSON string or bytes
        path: JSON path (e.g., '$.count')
        default: Default value if not found or not a number

    Returns:
        Float value at path, or default if not found
    """
    cdef bytes json_b
    if isinstance(data, str):
        json_b = data.encode("utf-8")
    else:
        json_b = bytes(data)
    cdef bytes path_b = path.encode("utf-8")
    cdef mg_str json_str = mg_str_n(json_b, len(json_b))
    cdef double value
    if mg_json_get_num(json_str, path_b, &value):
        return value
    return default


def json_get_bool(data, path: str, default=None):
    """Extract a boolean value from JSON by path.

    Args:
        data: JSON string or bytes
        path: JSON path (e.g., '$.enabled')
        default: Default value if not found or not a boolean

    Returns:
        Boolean value at path, or default if not found
    """
    cdef bytes json_b
    if isinstance(data, str):
        json_b = data.encode("utf-8")
    else:
        json_b = bytes(data)
    cdef bytes path_b = path.encode("utf-8")
    cdef mg_str json_str = mg_str_n(json_b, len(json_b))
    cdef cbool value = False
    if mg_json_get_bool(json_str, path_b, &value):
        # mg_json_get_bool returns true on success, value contains the actual boolean
        return value != 0
    return default


def json_get_long(data, path: str, default=0) -> int:
    """Extract an integer value from JSON by path.

    Args:
        data: JSON string or bytes
        path: JSON path (e.g., '$.id')
        default: Default value if not found or not an integer

    Returns:
        Integer value at path, or default if not found
    """
    cdef bytes json_b
    if isinstance(data, str):
        json_b = data.encode("utf-8")
    else:
        json_b = bytes(data)
    cdef bytes path_b = path.encode("utf-8")
    cdef mg_str json_str = mg_str_n(json_b, len(json_b))
    return mg_json_get_long(json_str, path_b, default)


def json_get_str(data, path: str) -> Optional[str]:
    """Extract a string value from JSON by path (automatically unescapes).

    Args:
        data: JSON string or bytes
        path: JSON path (e.g., '$.message')

    Returns:
        Unescaped string value at path, or None if not found
    """
    cdef bytes json_b
    if isinstance(data, str):
        json_b = data.encode("utf-8")
    else:
        json_b = bytes(data)
    cdef bytes path_b = path.encode("utf-8")
    cdef mg_str json_str = mg_str_n(json_b, len(json_b))
    cdef char *result = mg_json_get_str(json_str, path_b)
    if result == NULL:
        return None
    try:
        return result.decode("utf-8", "surrogateescape")
    finally:
        free(result)


# URL encoding
def url_encode(data: str) -> str:
    """URL-encode a string.

    Args:
        data: String to encode

    Returns:
        URL-encoded string
    """
    cdef bytes data_b = data.encode("utf-8")
    cdef size_t src_len = len(data_b)
    if src_len == 0:
        return ""
    # mg_url_encode checks `n + 4 >= len` before each byte, so the buffer
    # must be at least src_len * 3 + 4 to avoid premature truncation.
    cdef size_t buf_len = src_len * 3 + 4
    cdef char *buf = <char*>malloc(buf_len)
    cdef size_t result_len

    if buf == NULL:
        raise MemoryError("Failed to allocate buffer for URL encoding")

    try:
        result_len = mg_url_encode(data_b, src_len, buf, buf_len)
        if result_len == 0:
            raise ValueError("URL encoding failed (mg_url_encode returned 0)")
        return buf[:result_len].decode("ascii")
    finally:
        free(buf)


# Log level control
def log_set(int level) -> None:
    """Set the Mongoose C library log verbosity level.

    Args:
        level: One of MG_LL_NONE (0), MG_LL_ERROR (1), MG_LL_INFO (2),
               MG_LL_DEBUG (3), MG_LL_VERBOSE (4)
    """
    global mg_log_level
    mg_log_level = level


def log_get() -> int:
    """Return the current Mongoose C library log verbosity level."""
    return mg_log_level


# Multipart form parsing
def http_parse_multipart(body, offset=0) -> tuple:
    """Parse the next multipart form part from HTTP body.

    Args:
        body: HTTP body (str or bytes)
        offset: Offset to start parsing from

    Returns:
        Tuple of (next_offset, part_dict) where part_dict contains:
        - 'name': form field name
        - 'filename': filename (if file upload)
        - 'body': part data as bytes
        Returns (0, None) if no more parts.
    """
    cdef bytes body_b
    if isinstance(body, str):
        body_b = body.encode("utf-8")
    else:
        body_b = bytes(body)

    cdef mg_str body_str = mg_str_n(body_b, len(body_b))
    cdef mg_http_part part
    cdef size_t next_offset = mg_http_next_multipart(body_str, offset, &part)

    if next_offset == 0:
        return (0, None)

    part_dict = {
        'name': _mg_str_to_text(part.name),
        'filename': _mg_str_to_text(part.filename),
        'body': _mg_str_to_bytes(part.body),
    }

    return (next_offset, part_dict)


# ---------------------------------------------------------------------------
# RPC framework
# ---------------------------------------------------------------------------

cdef void _rpc_handler_bridge(mg_rpc_req *req) noexcept with gil:
    """C callback that dispatches to the Python RPC handler."""
    if req == NULL or req.rpc == NULL or req.rpc.fn_data == NULL:
        return
    cdef object handler = <object>req.rpc.fn_data
    cdef bytes err_msg
    py_req = RpcReq()
    py_req._req = req
    py_req._responded = False
    try:
        handler(py_req)
        if not py_req._responded:
            mg_rpc_err(req, -32603, "%.*s", 30,
                       "\"handler produced no response\"")
    except Exception as e:
        if not py_req._responded:
            err_msg = _json.dumps(str(e)).encode("utf-8")
            mg_rpc_err(req, -32603, "%.*s", <int>len(err_msg), <const char*>err_msg)
    finally:
        py_req._req = NULL


cdef class RpcReq:
    """Request object passed to RPC handler callbacks."""

    cdef mg_rpc_req *_req
    cdef bint _responded

    @property
    def frame(self) -> str:
        """The raw JSON-RPC request frame."""
        if self._req == NULL:
            return ""
        return _mg_str_to_text(self._req.frame)

    def ok(self, result_json: str) -> None:
        """Send a successful JSON-RPC response.

        Args:
            result_json: Raw JSON value for the "result" field.
                         Examples: '42', '"hello"', '[1,2,3]', '{"k":"v"}'
        """
        if self._req == NULL:
            raise RuntimeError("RpcReq is no longer valid")
        if self._responded:
            raise RuntimeError("Response already sent")
        cdef bytes b = result_json.encode("utf-8")
        mg_rpc_ok(self._req, "%.*s", <int>len(b), <const char*>b)
        self._responded = True

    def err(self, int code, message: str) -> None:
        """Send a JSON-RPC error response.

        Args:
            code: JSON-RPC error code (e.g. -32600 for invalid request)
            message: Human-readable error message
        """
        if self._req == NULL:
            raise RuntimeError("RpcReq is no longer valid")
        if self._responded:
            raise RuntimeError("Response already sent")
        cdef bytes b = _json.dumps(message).encode("utf-8")
        mg_rpc_err(self._req, code, "%.*s", <int>len(b), <const char*>b)
        self._responded = True


cdef class Rpc:
    """JSON-RPC dispatcher backed by mongoose's built-in RPC framework.

    Example::

        rpc = Rpc()

        def add_handler(req):
            a = json_get_num(req.frame, "$.params[0]")
            b = json_get_num(req.frame, "$.params[1]")
            req.ok(str(a + b))

        rpc.add("add", add_handler)

        # In your MG_EV_HTTP_MSG handler:
        response = rpc.process(msg.body_text)
        conn.reply(200, response, {"Content-Type": "application/json"})
    """

    cdef mg_rpc *_head
    cdef list _handlers  # prevent GC of Python callables

    def __cinit__(self):
        self._head = NULL
        self._handlers = []

    def __dealloc__(self):
        if self._head != NULL:
            mg_rpc_del(&self._head, NULL)
            self._head = NULL
        self._handlers = []

    def add(self, method: str, handler) -> None:
        """Register an RPC method handler.

        Args:
            method: Method name or pattern (supports mongoose glob matching)
            handler: Callable receiving an RpcReq argument
        """
        cdef bytes method_b = method.encode("utf-8")
        Py_INCREF(<object>handler)
        self._handlers.append(handler)
        mg_rpc_add(&self._head, mg_str_n(method_b, len(method_b)),
                   _rpc_handler_bridge, <void*>handler)

    def process(self, frame) -> str:
        """Dispatch a JSON-RPC request frame and return the response.

        Args:
            frame: JSON-RPC request string (or bytes)

        Returns:
            JSON-RPC response string, or empty string for notifications
        """
        cdef bytes frame_b
        if isinstance(frame, str):
            frame_b = (<str>frame).encode("utf-8")
        else:
            frame_b = bytes(frame)

        cdef mg_iobuf resp
        memset(&resp, 0, sizeof(resp))
        resp.align = 256

        cdef mg_rpc_req req
        memset(&req, 0, sizeof(req))
        req.head = &self._head
        req.pfn = mg_pfn_iobuf
        req.pfn_data = &resp
        req.frame = mg_str_n(frame_b, len(frame_b))

        mg_rpc_process(&req)

        cdef str result = ""
        if resp.buf != NULL and resp.len > 0:
            result = PyUnicode_DecodeUTF8(<char*>resp.buf, resp.len, "surrogateescape")
        mg_iobuf_free(&resp)
        return result

    @property
    def methods(self) -> list:
        """Return list of registered method patterns."""
        result = []
        cdef mg_rpc *h = self._head
        while h != NULL:
            if h.method.len > 0:
                result.append(_mg_str_to_text(h.method))
            h = h.next
        return result


# ---------------------------------------------------------------------------
# URL parsing utilities
# ---------------------------------------------------------------------------

def url_port(url: str) -> int:
    """Return the port number from a URL, or default port for the scheme."""
    cdef bytes url_b = url.encode("utf-8")
    return mg_url_port(url_b)


def url_host(url: str) -> str:
    """Return the host component of a URL."""
    cdef bytes url_b = url.encode("utf-8")
    return _mg_str_to_text(mg_url_host(url_b))


def url_user(url: str) -> str:
    """Return the username from a URL, or empty string if absent."""
    cdef bytes url_b = url.encode("utf-8")
    return _mg_str_to_text(mg_url_user(url_b))


def url_pass(url: str) -> str:
    """Return the password from a URL, or empty string if absent."""
    cdef bytes url_b = url.encode("utf-8")
    return _mg_str_to_text(mg_url_pass(url_b))


def url_uri(url: str) -> str:
    """Return the URI (path + query) from a URL."""
    cdef bytes url_b = url.encode("utf-8")
    cdef const char *uri = mg_url_uri(url_b)
    if uri == NULL:
        return "/"
    return uri.decode("utf-8", "surrogateescape")


def url_is_ssl(url: str) -> bool:
    """Return True if the URL scheme implies TLS (https, wss, mqtts, etc.)."""
    cdef bytes url_b = url.encode("utf-8")
    return mg_url_is_ssl(url_b) != 0


# ---------------------------------------------------------------------------
# Pattern matching
# ---------------------------------------------------------------------------

def match(s: str, pattern: str) -> tuple:
    """Match a string against a mongoose glob pattern.

    Pattern syntax:
        ?   matches any single character
        *   matches zero or more characters except '/'
        #   matches zero or more characters including '/'

    Each ?, *, or # in the pattern captures the matched substring.

    Args:
        s: String to match
        pattern: Glob pattern

    Returns:
        (matched, captures) where matched is bool and captures is a
        list of captured strings (one per wildcard in pattern).
    """
    cdef bytes s_b = s.encode("utf-8")
    cdef bytes p_b = pattern.encode("utf-8")
    cdef mg_str s_str = mg_str_n(s_b, len(s_b))
    cdef mg_str p_str = mg_str_n(p_b, len(p_b))
    # Max 20 capture slots (generous for any realistic pattern)
    cdef mg_str caps[20]
    memset(caps, 0, sizeof(caps))

    cdef bint matched = mg_match(s_str, p_str, caps)

    captures = []
    if matched:
        for i in range(20):
            if caps[i].buf == NULL:
                break
            captures.append(_mg_str_to_text(caps[i]))

    return (bool(matched), captures)


# ---------------------------------------------------------------------------
# HTTP variable extraction (newer API)
# ---------------------------------------------------------------------------

def http_var(buf, name: str) -> Optional[str]:
    """Extract a form/query variable from a buffer using mg_http_var.

    Unlike the older query_var() on HttpMessage (which uses a fixed 2048-byte
    buffer), this returns an mg_str view with no size limit.

    Args:
        buf: The buffer to search (str, bytes, or an HttpMessage whose
             query or body will NOT be auto-selected -- pass the specific
             field, e.g. ``msg.query`` or ``msg.body_text``).
        name: Variable name to look up.

    Returns:
        Decoded value string, or None if not found.
    """
    cdef bytes buf_b
    if isinstance(buf, str):
        buf_b = (<str>buf).encode("utf-8")
    else:
        buf_b = bytes(buf)
    cdef bytes name_b = name.encode("utf-8")
    cdef mg_str buf_str = mg_str_n(buf_b, len(buf_b))
    cdef mg_str name_str = mg_str_n(name_b, len(name_b))
    cdef mg_str result = mg_http_var(buf_str, name_str)
    if result.buf == NULL:
        return None
    return _mg_str_to_text(result)


# ---------------------------------------------------------------------------
# Hashing utilities
# ---------------------------------------------------------------------------

def md5(data) -> bytes:
    """Compute MD5 hash of data.

    Args:
        data: Input data (str or bytes)

    Returns:
        16-byte MD5 digest
    """
    cdef bytes data_b
    if isinstance(data, str):
        data_b = (<str>data).encode("utf-8")
    else:
        data_b = bytes(data)
    cdef mg_md5_ctx ctx
    cdef unsigned char digest[16]
    mg_md5_init(&ctx)
    mg_md5_update(&ctx, data_b, len(data_b))
    mg_md5_final(&ctx, digest)
    return PyBytes_FromStringAndSize(<char*>digest, 16)


def sha1(data) -> bytes:
    """Compute SHA1 hash of data.

    Args:
        data: Input data (str or bytes)

    Returns:
        20-byte SHA1 digest
    """
    cdef bytes data_b
    if isinstance(data, str):
        data_b = (<str>data).encode("utf-8")
    else:
        data_b = bytes(data)
    cdef mg_sha1_ctx ctx
    cdef unsigned char digest[20]
    mg_sha1_init(&ctx)
    mg_sha1_update(&ctx, data_b, len(data_b))
    mg_sha1_final(digest, &ctx)
    return PyBytes_FromStringAndSize(<char*>digest, 20)


def sha256(data) -> bytes:
    """Compute SHA256 hash of data.

    Args:
        data: Input data (str or bytes)

    Returns:
        32-byte SHA256 digest
    """
    cdef bytes data_b
    if isinstance(data, str):
        data_b = (<str>data).encode("utf-8")
    else:
        data_b = bytes(data)
    cdef unsigned char digest[32]
    mg_sha256(digest, <uint8_t*><const char*>data_b, len(data_b))
    return PyBytes_FromStringAndSize(<char*>digest, 32)


def hmac_sha256(key, data) -> bytes:
    """Compute HMAC-SHA256.

    Args:
        key: HMAC key (str or bytes)
        data: Input data (str or bytes)

    Returns:
        32-byte HMAC-SHA256 digest
    """
    cdef bytes key_b
    if isinstance(key, str):
        key_b = (<str>key).encode("utf-8")
    else:
        key_b = bytes(key)
    cdef bytes data_b
    if isinstance(data, str):
        data_b = (<str>data).encode("utf-8")
    else:
        data_b = bytes(data)
    cdef unsigned char digest[32]
    mg_hmac_sha256(digest, <uint8_t*><const char*>key_b, len(key_b),
                   <uint8_t*><const char*>data_b, len(data_b))
    return PyBytes_FromStringAndSize(<char*>digest, 32)


# ---------------------------------------------------------------------------
# Base64
# ---------------------------------------------------------------------------

def base64_encode(data) -> str:
    """Base64-encode data.

    Args:
        data: Input data (str or bytes)

    Returns:
        Base64-encoded string
    """
    cdef bytes data_b
    if isinstance(data, str):
        data_b = (<str>data).encode("utf-8")
    else:
        data_b = bytes(data)
    cdef size_t src_len = len(data_b)
    if src_len == 0:
        return ""
    # Base64 output is ceil(n/3)*4, plus room for NUL
    cdef size_t buf_len = ((src_len + 2) // 3) * 4 + 1
    cdef char *buf = <char*>malloc(buf_len)
    cdef size_t out_len
    if buf == NULL:
        raise MemoryError("Failed to allocate buffer for base64 encoding")
    try:
        out_len = mg_base64_encode(
            <const unsigned char*><const char*>data_b, src_len, buf, buf_len)
        return buf[:out_len].decode("ascii")
    finally:
        free(buf)


def base64_decode(data: str) -> bytes:
    """Base64-decode a string.

    Args:
        data: Base64-encoded string

    Returns:
        Decoded bytes
    """
    cdef bytes data_b = data.encode("ascii")
    cdef size_t src_len = len(data_b)
    if src_len == 0:
        return b""
    # Decoded output is at most ceil(n/4)*3
    cdef size_t buf_len = ((src_len + 3) // 4) * 3 + 1
    cdef char *buf = <char*>malloc(buf_len)
    cdef size_t out_len
    if buf == NULL:
        raise MemoryError("Failed to allocate buffer for base64 decoding")
    try:
        out_len = mg_base64_decode(data_b, src_len, buf, buf_len)
        return PyBytes_FromStringAndSize(buf, out_len)
    finally:
        free(buf)


# ---------------------------------------------------------------------------
# Misc utilities
# ---------------------------------------------------------------------------

def millis() -> int:
    """Return milliseconds since boot (monotonic clock)."""
    return mg_millis()


def random_bytes(size_t length) -> bytes:
    """Generate cryptographically random bytes.

    Args:
        length: Number of random bytes to generate

    Returns:
        Random bytes
    """
    if length == 0:
        return b""
    cdef unsigned char *buf = <unsigned char*>malloc(length)
    if buf == NULL:
        raise MemoryError("Failed to allocate buffer for random bytes")
    try:
        if not mg_random(buf, length):
            raise OSError("mg_random failed")
        return PyBytes_FromStringAndSize(<char*>buf, length)
    finally:
        free(buf)


def random_str(size_t length) -> str:
    """Generate a random printable string.

    Characters are drawn from 0-9, a-z, A-Z.

    Args:
        length: Desired string length (not including NUL)

    Returns:
        Random alphanumeric string
    """
    if length == 0:
        return ""
    # mg_random_str needs length+1 for NUL
    cdef char *buf = <char*>malloc(length + 1)
    if buf == NULL:
        raise MemoryError("Failed to allocate buffer for random string")
    try:
        mg_random_str(buf, length + 1)
        return buf[:length].decode("ascii")
    finally:
        free(buf)


def crc32(data, uint32_t initial=0) -> int:
    """Compute CRC32 checksum.

    Args:
        data: Input data (str or bytes)
        initial: Initial CRC value (default 0)

    Returns:
        CRC32 checksum as unsigned integer
    """
    cdef bytes data_b
    if isinstance(data, str):
        data_b = (<str>data).encode("utf-8")
    else:
        data_b = bytes(data)
    return mg_crc32(initial, data_b, len(data_b))


# Timer callback bridge - called from C, needs to acquire GIL
cdef void _timer_callback(void *arg) noexcept with gil:
    """C callback that bridges to Python timer handler.

    ``arg`` points to the Timer wrapper (Py_INCREF'd in timer_add).
    For non-repeating timers, mongoose will auto-delete the C timer
    immediately after this callback returns, so we clean up here.
    """
    if arg == NULL:
        return

    cdef PyObject *py_timer = <PyObject*> arg
    cdef Timer timer = <Timer> py_timer
    cdef Manager mgr
    try:
        # Skip callback if cancellation is pending
        if timer._callback is not None and not timer._cancelled:
            timer._callback()
    except Exception:
        import traceback
        traceback.print_exc()

    # If this is a one-shot timer, mongoose will auto-delete the C struct
    # right after we return.  Release our side now.
    if timer._timer != NULL and not (timer._timer.flags & MG_TIMER_REPEAT):
        timer._timer = NULL  # C side will free the struct
        timer._callback = None
        if timer._manager is not None:
            mgr = <Manager> timer._manager
            mgr._timers.discard(timer)
            timer._manager = None
        Py_DECREF(timer)


cdef class Timer:
    """Wrapper for Mongoose timer.

    The manager keeps an internal reference so the timer stays alive even if
    the caller discards the returned object.  Call :meth:`cancel` to stop a
    repeating timer early.
    """
    cdef mg_timer *_timer
    cdef object _callback
    cdef object _manager  # back-reference to owning Manager
    cdef bint _cancelled

    def __cinit__(self):
        self._timer = NULL
        self._callback = None
        self._manager = None
        self._cancelled = False

    def __dealloc__(self):
        pass

    def cancel(self):
        """Cancel this timer, removing it from the manager's event loop.

        Thread-safe.  The actual removal is deferred to the next
        ``Manager.poll()`` call, so the timer may fire one more time
        if ``poll()`` is already in progress.  Safe to call multiple times.
        """
        if self._cancelled or self._timer == NULL:
            return
        self._cancelled = True
        cdef Manager mgr
        if self._manager is not None:
            mgr = <Manager> self._manager
            with mgr._cancel_lock:
                mgr._cancel_queue.append(self)

    @property
    def active(self):
        """True if the timer has not been cancelled or completed."""
        return self._timer != NULL and not self._cancelled

