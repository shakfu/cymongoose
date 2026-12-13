from libc.stdint cimport uintptr_t, int64_t, uint64_t, uint32_t, uint16_t, uint8_t, int8_t
from libc.stddef cimport size_t
from libc.stdio cimport FILE
from libcpp cimport bool as cbool

cdef extern from "mongoose.h":
    ctypedef void (*mg_event_handler_t)(mg_connection *, int ev, void *ev_data)

    cdef enum:
        MG_MAX_HTTP_HEADERS = 30
        MG_PATH_MAX = 255
        MG_IO_SIZE = 16384

    cdef enum:
        MG_LL_NONE = 0
        MG_LL_ERROR = 1
        MG_LL_INFO = 2
        MG_LL_DEBUG = 3
        MG_LL_VERBOSE = 4

    int mg_log_level


    cdef enum:
        MG_EV_ERROR
        MG_EV_OPEN
        MG_EV_POLL
        MG_EV_RESOLVE
        MG_EV_CONNECT
        MG_EV_ACCEPT
        MG_EV_TLS_HS
        MG_EV_READ
        MG_EV_WRITE
        MG_EV_CLOSE
        MG_EV_HTTP_HDRS
        MG_EV_HTTP_MSG
        MG_EV_WS_OPEN
        MG_EV_WS_MSG
        MG_EV_WS_CTL
        MG_EV_MQTT_CMD
        MG_EV_MQTT_MSG
        MG_EV_MQTT_OPEN
        MG_EV_SNTP_TIME
        MG_EV_WAKEUP
        MG_EV_MDNS_REQ
        MG_EV_MDNS_RESP
        MG_EV_MODBUS_REQ
        MG_EV_USER

    cdef enum:
        WEBSOCKET_OP_CONTINUE = 0
        WEBSOCKET_OP_TEXT = 1
        WEBSOCKET_OP_BINARY = 2
        WEBSOCKET_OP_CLOSE = 8
        WEBSOCKET_OP_PING = 9
        WEBSOCKET_OP_PONG = 10

    cdef struct mg_str:
        char *buf
        size_t len

    cdef union mg_addr_union:
        uint8_t ip[16]
        uint32_t ip4
        uint64_t ip6[2]

    cdef struct mg_addr:
        mg_addr_union addr
        uint16_t port
        uint8_t scope_id
        bint is_ip6

    cdef struct mg_iobuf:
        unsigned char *buf
        size_t size
        size_t len
        size_t align

    cdef struct mg_connection:
        mg_connection *next
        mg_mgr *mgr
        mg_addr loc
        mg_addr rem
        void *fd
        unsigned long id
        mg_iobuf recv
        mg_iobuf send
        mg_iobuf prof
        mg_iobuf rtls
        mg_event_handler_t fn
        void *fn_data
        mg_event_handler_t pfn
        void *pfn_data
        char data[32]
        void *tls
        unsigned int is_listening
        unsigned int is_client
        unsigned int is_accepted
        unsigned int is_resolving
        unsigned int is_arplooking
        unsigned int is_connecting
        unsigned int is_tls
        unsigned int is_tls_hs
        unsigned int is_udp
        unsigned int is_websocket
        unsigned int is_mqtt5
        unsigned int is_hexdumping
        unsigned int is_draining
        unsigned int is_closing
        unsigned int is_full
        unsigned int is_tls_throttled
        unsigned int is_readable
        unsigned int is_writable

    cdef struct mg_mgr:
        mg_connection *conns
        mg_timer *timers
        void *userdata

    cdef struct mg_http_header:
        mg_str name
        mg_str value

    cdef struct mg_http_message:
        mg_str method
        mg_str uri
        mg_str query
        mg_str proto
        mg_http_header headers[MG_MAX_HTTP_HEADERS]
        mg_str body
        mg_str head
        mg_str message

    cdef struct mg_ws_message:
        mg_str data
        uint8_t flags

    cdef void mg_mgr_init(mg_mgr *mgr) nogil
    cdef void mg_mgr_free(mg_mgr *mgr) nogil
    cdef void mg_mgr_poll(mg_mgr *mgr, int msecs) nogil
    cdef mg_connection *mg_listen(mg_mgr *mgr, const char *url, mg_event_handler_t fn, void *fn_data) nogil
    cdef mg_connection *mg_connect(mg_mgr *mgr, const char *url, mg_event_handler_t fn, void *fn_data) nogil
    cdef bint mg_send(mg_connection *conn, const void *buf, size_t len) nogil
    cdef size_t mg_printf(mg_connection *conn, const char *fmt, ...) nogil
    cdef void mg_close_conn(mg_connection *conn) nogil
    cdef void mg_error(mg_connection *c, const char *fmt, ...) nogil
    cdef void mg_resolve(mg_connection *c, const char *url) nogil
    cdef void mg_resolve_cancel(mg_connection *c) nogil

    cdef mg_connection *mg_http_listen(mg_mgr *mgr, const char *url, mg_event_handler_t fn, void *fn_data) nogil
    cdef mg_connection *mg_http_connect(mg_mgr *mgr, const char *url, mg_event_handler_t fn, void *fn_data) nogil
    cdef void mg_http_reply(mg_connection *conn, int status_code, const char *headers, const char *body_fmt, ...) nogil
    cdef void mg_http_serve_dir(mg_connection *conn, mg_http_message *hm, mg_http_serve_opts *opts) nogil
    cdef mg_str *mg_http_get_header(mg_http_message *hm, const char *name) nogil
    cdef int mg_http_get_var(const mg_str *buf, const char *name, char *dst, size_t dst_len) nogil
    cdef int mg_url_decode(const char *s, size_t n, char *to, size_t to_len, int form) nogil
    cdef int mg_http_parse(const char *s, size_t len, mg_http_message *hm) nogil
    cdef int mg_http_get_request_len(const unsigned char *buf, size_t buf_len) nogil
    cdef void mg_http_printf_chunk(mg_connection *cnn, const char *fmt, ...) nogil
    cdef void mg_http_write_chunk(mg_connection *c, const char *buf, size_t len) nogil
    cdef void mg_http_creds(mg_http_message *hm, char *user, size_t user_len, char *_pass, size_t pass_len) nogil
    cdef long mg_http_upload(mg_connection *c, mg_http_message *hm, mg_fs *fs, const char *dir, size_t max_size) nogil
    cdef void mg_http_bauth(mg_connection *c, const char *user, const char *_pass) nogil
    cdef size_t mg_http_next_multipart(mg_str buf, size_t ofs, mg_http_part *part) nogil
    cdef void mg_http_serve_ssi(mg_connection *c, const char *root, const char *fullpath) nogil
    cdef mg_str mg_http_get_header_var(mg_str s, mg_str v) nogil
    cdef int mg_http_status(mg_http_message *hm) nogil

    cdef mg_connection *mg_ws_connect(mg_mgr *mgr, const char *url, mg_event_handler_t fn, void *fn_data, const char *fmt, ...) nogil
    cdef void mg_ws_upgrade(mg_connection *conn, mg_http_message *hm, const char *fmt, ...) nogil
    cdef size_t mg_ws_send(mg_connection *conn, const void *buf, size_t len, int op) nogil
    cdef size_t mg_ws_printf(mg_connection *conn, int op, const char *fmt, ...) nogil
    cdef size_t mg_ws_wrap(mg_connection *c, size_t len, int op) nogil
    # cdef size_t mg_ws_vprintf(mg_connection *c, int op, const char *fmt, va_list *ap)

    cdef struct mg_tls_opts:
        mg_str ca
        mg_str cert
        mg_str key
        mg_str name
        cbool skip_verification

    cdef void mg_tls_init(mg_connection *conn, const mg_tls_opts *opts) nogil
    cdef void mg_tls_free(mg_connection *conn) nogil

    cdef struct mg_http_serve_opts:
        const char *root_dir
        const char *ssi_pattern
        const char *extra_headers
        const char *mime_types
        const char *page404
        mg_fs *fs
        bint enable_delete
        bint enable_upload
        bint enable_dir_listing

    cdef struct mg_fs:
        pass

    cdef struct mg_http_part:
        mg_str name
        mg_str filename
        mg_str body

    cdef mg_str mg_str_n(const char *s, size_t n)

    # JSON parsing
    cdef int mg_json_get(mg_str json, const char *path, int *toklen)
    cdef mg_str mg_json_get_tok(mg_str json, const char *path)
    cdef cbool mg_json_get_num(mg_str json, const char *path, double *v)
    cdef cbool mg_json_get_bool(mg_str json, const char *path, cbool *v)
    cdef long mg_json_get_long(mg_str json, const char *path, long dflt)
    cdef char *mg_json_get_str(mg_str json, const char *path)
    cdef char *mg_json_get_hex(mg_str json, const char *path, int *len)
    cdef char *mg_json_get_b64(mg_str json, const char *path, int *len)
    cdef size_t mg_json_unescape(mg_str json, const char *path, char *buf, size_t len)
    cdef size_t mg_json_next(mg_str obj, size_t ofs, mg_str *key, mg_str *val)

    # Additional HTTP functions
    cdef void mg_http_serve_file(mg_connection *conn, mg_http_message *hm, const char *path, mg_http_serve_opts *opts) nogil

    # Wakeup
    cdef bint mg_wakeup(mg_mgr *mgr, unsigned long id, const void *buf, size_t len) nogil
    cdef bint mg_wakeup_init(mg_mgr *mgr) nogil

    # URL encoding
    cdef size_t mg_url_encode(const char *s, size_t n, char *buf, size_t len)

    # MQTT - Note: 'pass' field renamed to 'password' to avoid Python keyword
    cdef struct mg_mqtt_opts "mg_mqtt_opts":
        mg_str user
        mg_str password "pass"  # Real C name is 'pass'
        mg_str client_id
        mg_str topic
        mg_str message
        uint8_t qos
        uint8_t version
        uint16_t keepalive
        uint16_t retransmit_id
        bint retain
        bint clean

    cdef struct mg_mqtt_message:
        mg_str topic
        mg_str data
        mg_str dgram
        uint16_t id
        uint8_t cmd
        uint8_t qos
        uint8_t ack

    cdef mg_connection *mg_mqtt_connect(mg_mgr *mgr, const char *url, mg_mqtt_opts *opts, mg_event_handler_t fn, void *fn_data) nogil
    cdef mg_connection *mg_mqtt_listen(mg_mgr *mgr, const char *url, mg_event_handler_t fn, void *fn_data) nogil
    cdef void mg_mqtt_login(mg_connection *c, mg_mqtt_opts *opts) nogil
    cdef uint16_t mg_mqtt_pub(mg_connection *c, mg_mqtt_opts *opts) nogil
    cdef void mg_mqtt_sub(mg_connection *c, mg_mqtt_opts *opts) nogil
    cdef void mg_mqtt_ping(mg_connection *c) nogil
    cdef void mg_mqtt_pong(mg_connection *c) nogil
    cdef void mg_mqtt_disconnect(mg_connection *c, mg_mqtt_opts *opts) nogil
    cdef void mg_mqtt_unsub(mg_connection *c, const mg_mqtt_opts *opts) nogil

    # MQTT v5 property types
    cdef enum:
        MQTT_PROP_TYPE_BYTE
        MQTT_PROP_TYPE_STRING
        MQTT_PROP_TYPE_STRING_PAIR
        MQTT_PROP_TYPE_BINARY_DATA
        MQTT_PROP_TYPE_VARIABLE_INT
        MQTT_PROP_TYPE_INT
        MQTT_PROP_TYPE_SHORT

    cdef struct mg_mqtt_prop:
        uint8_t id
        uint32_t iv
        mg_str key
        mg_str val

    cdef size_t mg_mqtt_next_prop(mg_mqtt_message *msg, mg_mqtt_prop *prop, size_t ofs)

    # SNTP (Simple Network Time Protocol)
    cdef mg_connection *mg_sntp_connect(mg_mgr *mgr, const char *url, mg_event_handler_t fn, void *fn_data) nogil
    cdef void mg_sntp_request(mg_connection *c) nogil
    cdef int64_t mg_sntp_parse(const unsigned char *buf, size_t len) nogil

    # Timer API
    cdef struct mg_timer:
        uint64_t period_ms
        uint64_t expire
        unsigned flags
        void (*fn)(void *)
        void *arg
        mg_timer *next

    # Timer function pointer type - callback takes void* argument
    ctypedef void (*mg_timer_fn_t)(void *arg)

    # Timer flags
    cdef enum:
        MG_TIMER_ONCE = 0
        MG_TIMER_REPEAT = 1
        MG_TIMER_RUN_NOW = 2
        MG_TIMER_CALLED = 4
        MG_TIMER_AUTODELETE = 8

    cdef mg_timer *mg_timer_add(mg_mgr *mgr, uint64_t milliseconds, unsigned flags, mg_timer_fn_t fn, void *arg)
    cdef void mg_timer_free(mg_timer **head, mg_timer *timer)

    # I/O buffer management
    cdef void mg_iobuf_free(mg_iobuf *io)

    # Output function type
    ctypedef void (*mg_pfn_t)(char, void *)
    cdef void mg_pfn_iobuf(char ch, void *param)

    # RPC framework
    cdef struct mg_rpc:
        mg_rpc *next
        mg_str method
        void (*fn)(mg_rpc_req *)
        void *fn_data

    cdef struct mg_rpc_req:
        mg_rpc **head
        mg_rpc *rpc
        mg_pfn_t pfn
        void *pfn_data
        void *req_data
        mg_str frame

    cdef void mg_rpc_add(mg_rpc **head, mg_str method,
                         void (*handler)(mg_rpc_req *), void *handler_data)
    cdef void mg_rpc_del(mg_rpc **head, void (*handler)(mg_rpc_req *))
    cdef void mg_rpc_process(mg_rpc_req *req)
    cdef void mg_rpc_ok(mg_rpc_req *req, const char *fmt, ...)
    cdef void mg_rpc_err(mg_rpc_req *req, int code, const char *fmt, ...)
    cdef void mg_rpc_list(mg_rpc_req *req)

    # URL parsing
    cdef unsigned short mg_url_port(const char *url)
    cdef cbool mg_url_is_ssl(const char *url)
    cdef mg_str mg_url_host(const char *url)
    cdef mg_str mg_url_user(const char *url)
    cdef mg_str mg_url_pass(const char *url)
    cdef const char *mg_url_uri(const char *url)

    # Pattern matching
    cdef cbool mg_match(mg_str s, mg_str pattern, mg_str *caps)
    cdef cbool mg_span(mg_str s, mg_str *a, mg_str *b, char delim)

    # HTTP variable extraction (newer API)
    cdef mg_str mg_http_var(mg_str buf, mg_str name)

    # MD5 hashing
    ctypedef struct mg_md5_ctx:
        uint32_t buf[4]
        uint32_t bits[2]
        unsigned char in_[64]  # 'in' is a Python keyword

    cdef void mg_md5_init(mg_md5_ctx *c)
    cdef void mg_md5_update(mg_md5_ctx *c, const unsigned char *data, size_t len)
    cdef void mg_md5_final(mg_md5_ctx *c, unsigned char *digest)

    # SHA1 hashing
    ctypedef struct mg_sha1_ctx:
        uint32_t state[5]
        uint32_t count[2]
        unsigned char buffer[64]

    cdef void mg_sha1_init(mg_sha1_ctx *ctx)
    cdef void mg_sha1_update(mg_sha1_ctx *ctx, const unsigned char *data, size_t len)
    cdef void mg_sha1_final(unsigned char *digest, mg_sha1_ctx *ctx)

    # SHA256 hashing
    ctypedef struct mg_sha256_ctx:
        uint32_t state[8]
        uint64_t bits
        uint32_t len
        unsigned char buffer[64]

    cdef void mg_sha256_init(mg_sha256_ctx *ctx)
    cdef void mg_sha256_update(mg_sha256_ctx *ctx, const unsigned char *data, size_t len)
    cdef void mg_sha256_final(unsigned char *digest, mg_sha256_ctx *ctx)
    cdef void mg_sha256(uint8_t *dst, uint8_t *data, size_t datasz)
    cdef void mg_hmac_sha256(uint8_t *dst, uint8_t *key, size_t keysz,
                             uint8_t *data, size_t datasz)

    # Base64
    cdef size_t mg_base64_encode(const unsigned char *p, size_t n, char *buf, size_t buf_len)
    cdef size_t mg_base64_decode(const char *src, size_t n, char *dst, size_t dst_len)

    # Misc utilities
    cdef cbool mg_random(void *buf, size_t len)
    cdef char *mg_random_str(char *buf, size_t len)
    cdef uint32_t mg_crc32(uint32_t crc, const char *buf, size_t len)
    cdef uint64_t mg_millis()
    uint64_t mg_boot_timestamp_ms

    void mg_free(void *ptr)
