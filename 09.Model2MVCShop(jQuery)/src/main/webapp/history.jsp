<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c"  uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>열어본 상품 보기</title>
  <style>
    body{font-family:system-ui,-apple-system,Segoe UI,Roboto,Helvetica,Arial,sans-serif}
    h3{margin:12px 0 8px}
    #historyList a{display:block;margin:4px 0;text-decoration:none}
    #historyList a:hover{text-decoration:underline}
    .muted{opacity:.7}
  </style>
</head>	
<body>

  <h3>당신이 열어본 상품</h3>

  <!-- EL로 서버가 가진 쿠키(history) 값 주입 (없으면 빈 문자열) -->
  <input type="hidden" id="historyValue" value="${fn:escapeXml(cookie.history.value)}"/>

  <div id="historyList" class="muted">불러오는 중…</div>

  <script>
  (function(){
    function decodeCookieValue(v){
      if(!v) return '';
      try { return decodeURIComponent(v.replace(/\+/g, '%20')); } catch(e){ return v; }
    }
    function render(){
      var CTX  = '${ctx}';
      var box  = document.getElementById('historyList');
      var raw  = document.getElementById('historyValue').value || '';

      // 히든이 비었으면(쿠키가 HttpOnly가 아닌 경우) document.cookie에서 한 번 더 시도
      if(!raw){
        var m = document.cookie.match(/(?:^|;\s*)history=([^;]*)/);
        if(m && m[1]) raw = m[1];
      }

      raw = decodeCookieValue(raw);
      box.innerHTML = ''; // "불러오는 중…" 제거

      if(!raw){
        box.innerHTML = '<p class="muted">기록이 없습니다.</p>';
        return;
      }

      var items = raw.split(',').filter(function(v){ return v && v !== 'null'; });
      if(items.length === 0){
        box.innerHTML = '<p class="muted">기록이 없습니다.</p>';
        return;
      }

      var frag = document.createDocumentFragment();
      items.forEach(function(prodNo){
        var a = document.createElement('a');
        a.href   = CTX + '/getProduct.do?prodNo=' + encodeURIComponent(prodNo) + '&menu=search';
        a.target = 'rightFrame';
        a.textContent = '상품번호: ' + prodNo;
        frag.appendChild(a);
      });
      box.appendChild(frag);
    }

    // DOM이 준비되면 실행
    if(document.readyState === 'loading'){
      document.addEventListener('DOMContentLoaded', render);
    }else{
      render();
    }
  })();
  </script>

</body>
</html>
