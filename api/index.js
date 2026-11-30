/**
 * Vercel 函数入口：把已有的 Express app 原样交出去，不改动任何业务路由。
 * 非 Vercel 环境（本地 / Docker / Trae）不会 require 这个文件。
 */
const app = require('../server');

module.exports = async (req, res) => {
  try {
    await app.ready;
  } catch (e) {
    res.statusCode = 500;
    res.setHeader('content-type', 'application/json; charset=utf-8');
    res.end(JSON.stringify({ error: '存储初始化失败：' + (e.message || '未知错误') }));
    return;
  }
  app(req, res);
};
