using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;

public class SqliteHelper {
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_open_v2(byte[] filename, out IntPtr db, int flags, IntPtr zVfs);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_close(IntPtr db);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_prepare_v2(IntPtr db, byte[] zSql, int nByte, out IntPtr ppStmt, IntPtr pzTail);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_step(IntPtr pStmt);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_finalize(IntPtr pStmt);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_column_count(IntPtr pStmt);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr sqlite3_column_name(IntPtr pStmt, int iCol);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_column_type(IntPtr pStmt, int iCol);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr sqlite3_column_text(IntPtr pStmt, int iCol);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern long sqlite3_column_int64(IntPtr pStmt, int iCol);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern double sqlite3_column_double(IntPtr pStmt, int iCol);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr sqlite3_column_blob(IntPtr pStmt, int iCol);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_column_bytes(IntPtr pStmt, int iCol);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr sqlite3_errmsg(IntPtr db);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_bind_null(IntPtr pStmt, int idx);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_bind_int64(IntPtr pStmt, int idx, long val);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_bind_double(IntPtr pStmt, int idx, double val);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_bind_text(IntPtr pStmt, int idx, byte[] val, int nBytes, IntPtr freeProc);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_bind_blob(IntPtr pStmt, int idx, byte[] val, int nBytes, IntPtr freeProc);
    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern long sqlite3_last_insert_rowid(IntPtr db);

    [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
    public delegate int CompareDelegate(IntPtr pArg, int len1, IntPtr str1, int len2, IntPtr str2);

    [DllImport(@"C:\Program Files (x86)\Softouch\EasyWorship 7\sqlite3.dll", CallingConvention = CallingConvention.Cdecl)]
    public static extern int sqlite3_create_collation(IntPtr db, byte[] zName, int eTextRep, IntPtr pArg, CompareDelegate xCompare);

    private static readonly CompareDelegate Utf8UiCompare = delegate(IntPtr pArg, int len1, IntPtr str1, int len2, IntPtr str2) {
        byte[] b1 = new byte[len1];
        byte[] b2 = new byte[len2];
        if (len1 > 0) Marshal.Copy(str1, b1, 0, len1);
        if (len2 > 0) Marshal.Copy(str2, b2, 0, len2);
        string s1 = Encoding.UTF8.GetString(b1);
        string s2 = Encoding.UTF8.GetString(b2);
        return string.Compare(s1, s2, StringComparison.OrdinalIgnoreCase);
    };

    private static void RegisterCollations(IntPtr db) {
        sqlite3_create_collation(db, Encoding.UTF8.GetBytes("UTF8_U_CI\0"), 1, IntPtr.Zero, Utf8UiCompare);
    }

    public static string PtrToUtf8(IntPtr p) {
        if (p == IntPtr.Zero) return null;
        int len = 0;
        while (Marshal.ReadByte(p, len) != 0) len++;
        byte[] buf = new byte[len];
        Marshal.Copy(p, buf, 0, len);
        return Encoding.UTF8.GetString(buf);
    }

    public static List<Dictionary<string, object>> Query(string path, string sql) {
        IntPtr db;
        byte[] pBytes = Encoding.UTF8.GetBytes(path + "\0");
        int rc = sqlite3_open_v2(pBytes, out db, 1, IntPtr.Zero);
        if (rc != 0) throw new Exception("Open failed: " + rc);
        try {
            RegisterCollations(db);
            IntPtr stmt;
            byte[] sBytes = Encoding.UTF8.GetBytes(sql + "\0");
            rc = sqlite3_prepare_v2(db, sBytes, -1, out stmt, IntPtr.Zero);
            if (rc != 0) throw new Exception("Prepare failed: " + PtrToUtf8(sqlite3_errmsg(db)));
            try {
                var rows = new List<Dictionary<string, object>>();
                int cols = sqlite3_column_count(stmt);
                while (sqlite3_step(stmt) == 100) {
                    var row = new Dictionary<string, object>();
                    for (int i = 0; i < cols; i++) {
                        string name = PtrToUtf8(sqlite3_column_name(stmt, i));
                        int t = sqlite3_column_type(stmt, i);
                        if (t == 5) row[name] = null;
                        else if (t == 1) row[name] = sqlite3_column_int64(stmt, i);
                        else if (t == 2) row[name] = sqlite3_column_double(stmt, i);
                        else if (t == 4) {
                            int bLen = sqlite3_column_bytes(stmt, i);
                            byte[] b = new byte[bLen];
                            if (bLen > 0) Marshal.Copy(sqlite3_column_blob(stmt, i), b, 0, bLen);
                            row[name] = b;
                        }
                        else row[name] = PtrToUtf8(sqlite3_column_text(stmt, i));
                    }
                    rows.Add(row);
                }
                return rows;
            } finally { sqlite3_finalize(stmt); }
        } finally { sqlite3_close(db); }
    }

    public static long Execute(string path, string sql, params object[] args) {
        IntPtr db;
        byte[] pBytes = Encoding.UTF8.GetBytes(path + "\0");
        int rc = sqlite3_open_v2(pBytes, out db, 6, IntPtr.Zero);
        if (rc != 0) throw new Exception("Open failed: " + rc);
        try {
            RegisterCollations(db);
            return ExecuteOnDb(db, sql, args);
        } finally { sqlite3_close(db); }
    }

    public static void RunBatch(string path, Action<IntPtr> work) {
        IntPtr db;
        byte[] pBytes = Encoding.UTF8.GetBytes(path + "\0");
        int rc = sqlite3_open_v2(pBytes, out db, 6, IntPtr.Zero);
        if (rc != 0) throw new Exception("Open failed: " + rc);
        try {
            RegisterCollations(db);
            ExecuteOnDb(db, "PRAGMA foreign_keys = ON;");
            ExecuteOnDb(db, "BEGIN IMMEDIATE;");
            try {
                work(db);
                ExecuteOnDb(db, "COMMIT;");
            } catch {
                try { ExecuteOnDb(db, "ROLLBACK;"); } catch {}
                throw;
            }
        } finally { sqlite3_close(db); }
    }

    public static long ExecuteOnDb(IntPtr db, string sql, params object[] args) {
        IntPtr stmt;
        byte[] sBytes = Encoding.UTF8.GetBytes(sql + "\0");
        int rc = sqlite3_prepare_v2(db, sBytes, -1, out stmt, IntPtr.Zero);
        if (rc != 0) throw new Exception("Prepare failed: " + PtrToUtf8(sqlite3_errmsg(db)) + " SQL: " + sql);
        var pinned = new List<GCHandle>();
        try {
            for (int i = 0; i < args.Length; i++) {
                object val = args[i];
                int idx = i + 1;
                if (val == null || val is DBNull) {
                    sqlite3_bind_null(stmt, idx);
                } else if (val is long || val is int || val is short || val is byte || val is bool) {
                    long lv = (val is bool) ? ((bool)val ? 1L : 0L) : Convert.ToInt64(val);
                    sqlite3_bind_int64(stmt, idx, lv);
                } else if (val is double || val is float || val is decimal) {
                    sqlite3_bind_double(stmt, idx, Convert.ToDouble(val));
                } else if (val is byte[]) {
                    byte[] b = (byte[])val;
                    var h = GCHandle.Alloc(b, GCHandleType.Pinned);
                    pinned.Add(h);
                    sqlite3_bind_blob(stmt, idx, b, b.Length, IntPtr.Zero);
                } else {
                    byte[] b = Encoding.UTF8.GetBytes(val.ToString());
                    var h = GCHandle.Alloc(b, GCHandleType.Pinned);
                    pinned.Add(h);
                    sqlite3_bind_text(stmt, idx, b, b.Length, IntPtr.Zero);
                }
            }
            rc = sqlite3_step(stmt);
            if (rc != 101 && rc != 100) throw new Exception("Step failed: " + rc + " " + PtrToUtf8(sqlite3_errmsg(db)));
            return sqlite3_last_insert_rowid(db);
        } finally {
            sqlite3_finalize(stmt);
            foreach (var h in pinned) h.Free();
        }
    }
}
