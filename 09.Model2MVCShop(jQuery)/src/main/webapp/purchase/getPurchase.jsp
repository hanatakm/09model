<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>구매 상세</title>
  <script src="http://code.jquery.com/jquery-2.1.4.min.js"></script>
  <style>
    .ui-card {max-width:880px;margin:24px auto;padding:20px;border-radius:16px;box-shadow:0 8px 24px rgba(0,0,0,.08);background:rgba(255,255,255,.75)}
    .row{display:grid;grid-template-columns:160px 1fr;gap:10px;align-items:center;margin:8px 0}
    .ui-actions{display:flex;gap:8px;justify-content:flex-end;margin-top:16px}
    .ui-btn{padding:8px 14px;border-radius:10px;border:1px solid #ddd;background:#fff;cursor:pointer}
    .ui-btn.accent{background:#DF8F6B;color:#fff;border-color:#DF8F6B}
    .badge{display:inline-block;padding:4px 8px;border-radius:999px;border:1px solid #ddd}
    .muted{color:#777}
  </style>
</head>
<body>

<%-- 컨트롤러/서비스가 넣어준 purchase 우선 사용 --%>
<c:set var="purchase" value="${requestScope.purchase != null ? requestScope.purchase : purchase}"/>

<div id="purchaseView"
     data-tran-no="${empty purchase ? '' : purchase.tranNo}">
  <div class="ui-card">
    <h2>구매 상세</h2>

    <c:choose>
      <c:when test="${empty purchase}">
        <p class="muted">구매 내역을 찾을 수 없습니다.</p>
        <div class="ui-actions">
          <a class="ui-btn" href="<c:url value='/purchase/listPurchase'/>">구매목록</a>
        </div>
      </c:when>

      <c:otherwise>
        <div class="row"><label>거래번호</label><div>${purchase.tranNo}</div></div>
        <div class="row"><label>상품번호</label><div>${purchase.purchaseProd.prodNo}</div></div>
        <div class="row"><label>상품명</label><div>${purchase.purchaseProd.prodName}</div></div>
        <div class="row"><label>결제수단</label><div>${purchase.paymentOption}</div></div>
        <div class="row"><label>상태코드</label><div><span class="badge">${purchase.tranCode}</span></div></div>

        <%-- 날짜는 원본 그대로 출력하고, data-date로 화면 포맷(YYYYMMDD) 적용 --%>
        <div class="row"><label>주문일자</label><div><span data-date="orderDate">${purchase.orderDate}</span></div></div>
        <div class="row"><label>배송요청일</label><div><span data-date="divyDate">${purchase.divyDate}</span></div></div>

        <div class="row"><label>수령인</label><div>${purchase.receiverName}</div></div>
        <div class="row"><label>수령 연락처</label><div>${purchase.receiverPhone}</div></div>
        <div class="row"><label>배송지</label><div>${purchase.divyAddr}</div></div>
        <div class="row"><label>요청사항</label><div>${purchase.divyRequest}</div></div>

        <div class="ui-actions">
          <a class="ui-btn" href="<c:url value='/purchase/listPurchase'/>">구매목록</a>
     

    
      </c:otherwise>
    </c:choose>
  </div>
</div>

<!-- ===== 스크립트: 페이지 하단에 모두 모음 ===== -->
<script>
(function (w, $) {
  "use strict";

  // 문자열/Date → YYYYMMDD
  function toYYYYMMDD(v) {
    if (!v) return "";
    // Date 객체면 변환
    if (Object.prototype.toString.call(v) === "[object Date]") {
      if (isNaN(v.getTime())) return "";
      var y = v.getFullYear();
      var m = ("0" + (v.getMonth() + 1)).slice(-2);
      var d = ("0" + v.getDate()).slice(-2);
      return "" + y + m + d;
    }
    // 문자열: 모든 구분자 제거 후 앞 8자리
    var s = String(v).replace(/[-\/ :.]/g, "");
    return s.length >= 8 ? s.slice(0, 8) : "";
  }

  // URL에 tranNo가 없고, 모델 tranNo가 있으면 즉시 교정
  function ensureTranNoInUrl(modelTranNo, basePath) {
    try {
      var params = new URLSearchParams(location.search);
      if (!params.has("tranNo") && modelTranNo) {
        var base = basePath || "/purchase/getPurchase";
        location.replace(base + "?tranNo=" + encodeURIComponent(modelTranNo));
      }
    } catch (e) { /* 구형 브라우저는 무시 */ }
  }

  // DOM 내 data-date 요소 텍스트를 YYYYMMDD로 통일
  function normalizeDates($root) {
    $root.find("[data-date]").each(function () {
      var $el = $(this);
      var raw = $.trim($el.text());
      var ymd = toYYYYMMDD(raw);
      $el.text(ymd || "-");
    });
  }

  // data-base에 tranNo를 붙여 안전 href 생성
  function wireLinks($root, tranNo) {
    $root.find("[data-base]").each(function () {
      var $a = $(this);
      var base = $a.data("base");
      var t = $a.data("tran") || tranNo;
      if (base && t) {
        $a.attr("href", base + "?tranNo=" + encodeURIComponent(t));
      }
    });
  }

  // ===== 실행 =====
  $(function(){
    var $root = $("#purchaseView");
    var tranNo = $root.data("tran-no") || "";

    // 1) URL 교정 (forward 대비)
    ensureTranNoInUrl(tranNo, "<c:url value='/purchase/getPurchase'/>");

    // 2) 날짜 포맷
    normalizeDates($root);

    // 3) 링크 생성
    wireLinks($root, tranNo);
  });

})(window, jQuery);
</script>
</body>
</html>
