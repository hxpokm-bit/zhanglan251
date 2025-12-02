// storage.js
// 和 Supabase 中的 "reservations" 表交互（主用云端，顺带维护一份本地缓存）

(function () {
  const TABLE = "reservations";

  /**
   * 数据库行（snake_case） -> 前端对象（camelCase）
   */
  function toLocalReservation(row) {
    if (!row) return null;
    return {
      id: row.id,
      name: row.name,
      instrument: row.instrument,
      date: row.date,                // Supabase: date 类型，前端用字符串
      startTime: row.start_time,
      endTime: row.end_time,
      temperature: row.temperature || "",
      purpose: row.purpose || "",
      createdAt: row.created_at || null,
    };
  }

  /**
   * 前端对象（camelCase） -> 数据库行（snake_case）
   */
  function toDbRow(reservation) {
    if (!reservation) return null;
    return {
      id: reservation.id, // 你现在在前端用 Date.now().toString() 生成
      name: reservation.name,
      instrument: reservation.instrument,
      date: reservation.date,
      start_time: reservation.startTime,
      end_time: reservation.endTime,
      temperature: reservation.temperature || null,
      purpose: reservation.purpose || null,
    };
  }

  /**
   * 简单本地缓存（可选）
   */
  function saveToLocalCache(reservation) {
    try {
      const key = "reservations_cache";
      const list = JSON.parse(localStorage.getItem(key) || "[]");
      const filtered = list.filter((r) => r.id !== reservation.id);
      filtered.push(reservation);
      localStorage.setItem(key, JSON.stringify(filtered));
    } catch (e) {
      console.warn("无法写入本地缓存：", e);
    }
  }

  function readFromLocalCache() {
    try {
      const key = "reservations_cache";
      return JSON.parse(localStorage.getItem(key) || "[]");
    } catch (e) {
      console.warn("无法读取本地缓存：", e);
      return [];
    }
  }

  /**
   * 真正的 API
   */
  const api = {
    /**
     * 读取所有预约（按日期 + 开始时间排序）
     */
    async getReservations() {
      const client = window.supabaseClient;
      if (!client) {
        console.warn("⚠️ 没有 Supabase 客户端，返回本地缓存数据");
        return readFromLocalCache();
      }

      const { data, error } = await client
        .from(TABLE)
        .select("*")
        .order("date", { ascending: true })
        .order("start_time", { ascending: true });

      if (error) {
        console.error("Supabase getReservations error:", error);
        // 抛出错误，让 make-reservation.html 里去显示 warning
        throw error;
      }

      const list = (data || []).map(toLocalReservation);
      // 更新一下本地缓存
      try {
        localStorage.setItem("reservations_cache", JSON.stringify(list));
      } catch (e) {
        console.warn("更新本地缓存失败：", e);
      }
      return list;
    },

    /**
     * 保存一个预约到 Supabase
     */
async saveReservation(reservation) {
  const client = window.supabaseClient;
  if (!client) {
    console.warn("⚠️ 没有 Supabase 客户端，只保存到本地缓存");
    // 本地只用一份浅拷贝即可
    const local = { ...reservation };   // ✅ 修正这里
    saveToLocalCache(local);
    return local;
  }

  const row = toDbRow(reservation);

  const { data, error } = await client
    .from(TABLE)
    .insert(row)     // 这里用单个对象没问题（也可以写成 .insert([row])）
    .select("*")
    .single();       // 返回插入后的那一行

  if (error) {
    console.error("Supabase saveReservation error:", error);
    throw error;
  }

  const saved = toLocalReservation(data);
  // 同步到本地缓存
  saveToLocalCache(saved);
  return saved;
} // 返回插入后的那一行

      if (error) {
        console.error("Supabase saveReservation error:", error);
        throw error;
      }

      const saved = toLocalReservation(data);
      // 同步到本地缓存
      saveToLocalCache(saved);
      return saved;
    },

    /**
     * （可选）按 id 删除预约，视以后是否需要
     */
    async deleteReservation(id) {
      const client = window.supabaseClient;
      if (!client) {
        console.warn("⚠️ 没有 Supabase 客户端，无法删除云端记录");
        return;
      }

      const { error } = await client
        .from(TABLE)
        .delete()
        .eq("id", id);

      if (error) {
        console.error("Supabase deleteReservation error:", error);
        throw error;
      }

      // 同步删除本地缓存
      const key = "reservations_cache";
      try {
        const list = JSON.parse(localStorage.getItem(key) || "[]");
        const filtered = list.filter((r) => r.id !== id);
        localStorage.setItem(key, JSON.stringify(filtered));
      } catch (e) {
        console.warn("删除本地缓存失败：", e);
      }
    },
  };

  // 把 API 暴露到全局，给 make-reservation.html 用
  window.Storage = api;

  console.log("✅ Storage 模块已初始化（使用 Supabase reservations 表）");
})();
