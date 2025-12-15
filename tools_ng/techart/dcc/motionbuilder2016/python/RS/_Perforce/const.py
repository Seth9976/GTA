"""
Constant values used by the P4 libs

Ported from the streams.
"""
from RS import Config


class Commands(object):
    """
    Consts for all the terminal commands that perforce has.
    """
    ADD = "add"
    ADMIN = "admin"
    ANNOTATE = "annotate"
    ARCHIVE = "archive"
    ATTRIBUTE = "attribute"
    BRANCH = "branch"
    BRANCHES = "branches"
    CACHEPURGE = "cachepurge"
    CHANGE = "change"
    CHANGELIST = "changelist"
    CHANGELISTS = "changelists"
    CHANGES = "changes"
    CLEAN = "clean"
    CLIENT = "client"
    CLIENTS = "clients"
    CLONE = "clone"
    CONFIGURE = "configure"
    COPY = "copy"
    COUNTER = "counter"
    COUNTERS = "counters"
    CSTAT = "cstat"
    DBSCHEMA = "dbschema"
    DBSTAT = "dbstat"
    DBVERIFY = "dbverify"
    DELETE = "delete"
    DEPOT = "depot"
    DEPOTS = "depots"
    DESCRIBE = "describe"
    DIFF = "diff"
    DIFF2 = "diff2"
    DIRS = "dirs"
    DISKSPACE = "diskspace"
    EDIT = "edit"
    EXPORT = "export"
    FETCH = "fetch"
    FILELOG = "filelog"
    FILES = "files"
    FIX = "fix"
    FIXES = "fixes"
    FLUSH = "flush"
    FSTAT = "fstat"
    GREP = "grep"
    GROUP = "group"
    GROUPS = "groups"
    HAVE = "have"
    HELP = "help"
    IGNORES = "ignores"
    INFO = "info"
    INIT = "init"
    INTEGRATE = "integrate"
    INTEGRATED = "integrated"
    INTERCHANGES = "interchanges"
    ISTAT = "istat"
    JOB = "job"
    JOBS = "jobs"
    JOBSPEC = "jobspec"
    JOURNALCOPY = "journalcopy"
    JOURNALDBCHECKSUMS = "journaldbchecksums"
    JOURNALS = "journals"
    KEY = "key"
    KEYS = "keys"
    LABEL = "label"
    LABELS = "labels"
    LABELSYNC = "labelsync"
    LDAP = "ldap"
    LDAPS = "ldaps"
    LDAPSYNC = "ldapsync"
    LICENSE = "license"
    LIST = "list"
    LOCK = "lock"
    LOCKSTAT = "lockstat"
    LOGAPPEND = "logappend"
    LOGGER = "logger"
    LOGIN = "login"
    LOGOUT = "logout"
    LOGPARSE = "logparse"
    LOGROTATE = "logrotate"
    LOGSCHEMA = "logschema"
    LOGSTAT = "logstat"
    LOGTAIL = "logtail"
    MERGE = "merge"
    MONITOR = "monitor"
    MOVE = "move"
    OBLITERATE = "obliterate"
    OPENED = "opened"
    PASSWD = "passwd"
    PING = "ping"
    POPULATE = "populate"
    PRINT = "print"
    PROPERTY = "property"
    PROTECT = "protect"
    PROTECTS = "protects"
    PROXY = "proxy"
    PRUNE = "prune"
    PULL = "pull"
    PUSH = "push"
    RECONCILE = "reconcile"
    RELOAD = "reload"
    REMOTE = "remote"
    REMOTES = "remotes"
    RENAME = "rename"
    RENAMEUSER = "renameuser"
    REOPEN = "reopen"
    REPLICATE = "replicate"
    RESOLVE = "resolve"
    RESOLVED = "resolved"
    RESTORE = "restore"
    RESUBMIT = "resubmit"
    REVERT = "revert"
    REVIEW = "review"
    REVIEWS = "reviews"
    SERVER = "server"
    SERVERID = "serverid"
    SERVERS = "servers"
    SET = "set"
    SHELVE = "shelve"
    SIZES = "sizes"
    STATUS = "status"
    STREAM = "stream"
    STREAMS = "streams"
    SUBMIT = "submit"
    SWITCH = "switch"
    SYNC = "sync"
    TAG = "tag"
    TICKETS = "tickets"
    TRIGGERS = "triggers"
    TRUST = "trust"
    TYPEMAP = "typemap"
    UNLOAD = "unload"
    UNLOCK = "unlock"
    UNSHELVE = "unshelve"
    UNSUBMIT = "unsubmit"
    UNZIP = "unzip"
    UPDATE = "update"
    USER = "user"
    USERS = "users"
    VERIFY = "verify"
    WHERE = "where"
    WORKSPACE = "workspace"
    WORKSPACES = "workspaces"
    ZIP = "zip"


class Servers(object):
    """
    P4 Server Addresses
    """
    GAME = Config.User.P4ServerDefault
    MOCAP = Config.User.P4ServerMocap
    DEVELOPMENT = "rsgedip4t1:1667"


class DepotNames(object):
    """
    Constants for the supported depot names.
    """
    GAME = "Game"
    MOCAP = "Mocap"
    DEVELOPMENT = "Development"


class FileInfoTypes(object):
    """
    Constants of the valid keys for use with GetFileInfo
    """
    TIME = "time"
    PATH = "path"
    STATUS = "status"
    DESC = "desc"
    CLIENT = "client"
    CHANGE = "change"
    CHANGE_TYPE = "changeType"
    USER = "user"


class ChangelistTypes(object):
    """
    Constants of the different states of a changelist
    """
    PENDING = "pending"
    SHELVED = "shelved"
    SUBMITTED = "submitted"


class ActionTypes(object):
    """
    Perform Actions are a note of the last performed action on a file at given revision or changelist
    """
    UNKNOWN = "unknown"
    ADD = "add"
    EDIT = "edit"
    DELETE = "delete"
    BRANCH = "branch"
    MOVE_ADD = "move/add"
    MOVE_DELETE = "move/delete"
    INTEGRATE = "integrate"
    IMPORT = "import"
    PURGE = "purge"
    ARCHIVE = "archive"

    # List of all the actions, do not change order as this is the order determined by Helix P4
    ACTIONS = (UNKNOWN, ADD, EDIT, DELETE, BRANCH, MOVE_ADD, MOVE_DELETE, INTEGRATE, IMPORT, PURGE, ARCHIVE)


class ExceptionLevels(object):
    """
    Perforce exception levels that determine whether errors get raised or not

    0 = disables all exception handling and makes the interface completely procedural;
        you are responsible for checking the p4.errors and p4.warnings arrays.
    1 = causes exceptions to be raised only when errors are encountered.
    2 = causes exceptions to be raised for both errors and warnings.
    """
    NO_ERRORS = 0
    ONLY_ERRORS = 1
    ERRORS_AND_WARNINGS = 2


class SpecialCharacters(object):
    """
    Stores special characters that can't be used in p4 commands.
    """
    SPECIAL_CHARS = ("%", "#", "@")
    ASCII_CHARS = ("%25", "%23", "%40")
    REGEX = ("%25|%23|%40", "%23", "%40")
    SPECIAL_CHARS_MATRIX = set([(SPECIAL_CHARS[index],
                                 ASCII_CHARS[index],
                                 REGEX[index]) for index in xrange(3)])
