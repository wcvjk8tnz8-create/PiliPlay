import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/reply.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models_new/reply/reply.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/num_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Shorts 评论面板（抖音式底部半屏）。
class ShortsComments extends StatefulWidget {
  const ShortsComments({
    super.key,
    required this.aid,
    required this.count,
    required this.onSent,
  });

  final int aid;
  final int count;
  final VoidCallback onSent;

  @override
  State<ShortsComments> createState() => _ShortsCommentsState();
}

class _ShortsCommentsState extends State<ShortsComments> {
  final List<ReplyItemModel> _replies = <ReplyItemModel>[];
  final TextEditingController _input = TextEditingController();
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ReplyHttp.replyList(
        isLogin: Accounts.main.isLogin,
        oid: widget.aid,
        nextOffset: '',
        type: 1,
        page: 1,
        sort: 1,
      );
      final list = switch (res) {
        Success(:final response) => response.replies ?? <ReplyItemModel>[],
        _ => <ReplyItemModel>[],
      };
      if (!mounted) return;
      setState(() {
        _replies
          ..clear()
          ..addAll(list);
        _loading = false;
        if (!res.isSuccess) _error = res.toString();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    if (!Accounts.main.isLogin) {
      SmartDialog.showToast('请先登录 B 站账号');
      return;
    }
    setState(() => _sending = true);
    final res = await VideoHttp.replyAdd(
      type: 1,
      oid: widget.aid,
      message: text,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (res.isSuccess) {
      _input.clear();
      widget.onSent();
      SmartDialog.showToast('评论已发布');
      await _load();
    } else {
      res.toast();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.68,
        child: Column(
          children: <Widget>[
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text('评论 ${NumUtils.numFormat(widget.count)}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _load,
                    child: const Icon(Icons.refresh_outlined,
                        size: 16, color: Colors.white54),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Colors.white12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Text('加载失败：$_error',
                              style: const TextStyle(color: Colors.white54)))
                      : _replies.isEmpty
                          ? const Center(
                              child: Text('还没有评论，来抢个沙发',
                                  style: TextStyle(color: Colors.white54)))
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: _replies.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, i) =>
                                  _replyTile(_replies[i]),
                            ),
            ),
            const Divider(height: 1, color: Colors.white12),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _input,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: Accounts.main.isLogin
                            ? '说点什么…'
                            : '登录后可以发评论',
                        hintStyle: const TextStyle(color: Colors.white38),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _replyTile(ReplyItemModel r) {
    final member = r.member;
    final face = member?.avatar;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipOval(
            child: face == null || face.isEmpty
                ? Container(width: 32, height: 32, color: Colors.white12)
                : NetworkImgLayer(src: face, width: 32, height: 32),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(member?.uname ?? '用户',
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 11)),
                const SizedBox(height: 3),
                Text(r.content?.message ?? '',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 13)),
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    const Icon(Icons.thumb_up_alt_outlined,
                        size: 12, color: Colors.white38),
                    const SizedBox(width: 4),
                    Text(NumUtils.numFormat(r.like ?? 0),
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
