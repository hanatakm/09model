<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>



<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>상품상세</title>
  <link rel="stylesheet" href="<c:url value='/css/admin.css'/>" type="text/css">
  <script src="http://code.jquery.com/jquery-2.1.4.min.js"></script>
  
  <c:set var="sold" value="${product.tranCode eq 'CMP' or product.status eq 'SOLD_OUT'}"/>
  
</head>
<body>

<c:set var="menuVal" value="${empty param.menu ? 'search' : param.menu}"/>

<!-- ====== 타이틀 ====== -->
<table width="100%" border="0" cellspacing="0" cellpadding="0">
  <tr><td class="ct_ttl01">상품상세</td></tr>
</table>

<!-- ====== 상세 ====== -->
<table width="100%" border="0" cellspacing="0" cellpadding="0" style="margin-top:12px;">
  <tr><td width="120" class="ct_write">상품번호</td><td class="ct_write01">${product.prodNo}</td></tr>
  <tr><td class="ct_write">상품명</td><td class="ct_write01">${product.prodName}</td></tr>
  <tr><td class="ct_write">상세</td><td class="ct_write01">${product.prodDetail}</td></tr>
  <tr><td class="ct_write">제조일</td><td class="ct_write01">${product.manufactureDay}</td></tr>
  <tr><td class="ct_write">가격</td><td class="ct_write01">${product.price}</td></tr>
  <tr><td class="ct_write">등록일</td><td class="ct_write01">${product.regDate}</td></tr>

  <!-- 이미지 1~3 (경로는 DB/Service가 준 값 그대로 사용) -->
<c:if test="${not empty product.imageFile}">
  <tr>
    <td class="ct_write">이미지1</td>
    <td class="ct_write01">
      <img src="<c:url value='/uploads/${product.imageFile}'/>"
           style="max-width:240px;" alt="상품 이미지1"/>
    </td>
  </tr>
</c:if>

<c:if test="${not empty product.imageFile2}">
  <tr>
    <td class="ct_write">이미지2</td>
    <td class="ct_write01">
      <img src="<c:url value='/uploads/${product.imageFile2}'/>"
           style="max-width:240px;" alt="상품 이미지2"/>
    </td>
  </tr>
</c:if>

<c:if test="${not empty product.imageFile3}">
  <tr>
    <td class="ct_write">이미지3</td>
    <td class="ct_write01">
      <img src="<c:url value='/uploads/${product.imageFile3}'/>"
           style="max-width:240px;" alt="상품 이미지3"/>
    </td>
  </tr>
</c:if>	


</table>

<!-- ====== 액션(전부 a 링크, GET) ====== -->
<div style="margin-top:12px; text-align:center;">
  <c:if test="${user.role == 'admin'}">
    <!-- 수정 화면은 GET으로 -->
    <a class="ct_btn02"
       href="<c:url value='/product/updateProductView?prodNo=${product.prodNo}&menu=${menuVal}'/>"
       target="rightFrame">수정</a>
    &nbsp;&nbsp;
  </c:if>

<a class="ui-btn accent buy-btn"
   data-sold="${sold ? 'Y' : 'N'}"
   href="<c:url value='/purchase/addPurchaseView?prodNo=${product.prodNo}'/>"
   target="rightFrame">
  구매하기
</a>

  &nbsp;&nbsp;

  <!-- 목록은 현재 메뉴 유지 -->
  <a class="ct_btn02"
     href="<c:url value='/product/listProduct?menu=${menuVal}'/>"
     target="rightFrame">목록</a>
</div>
<style>
  .buy-btn.disabled{
    pointer-events:none;
    opacity:.55;
    text-decoration:line-through;
    cursor:default;
  }
</style>


<script>
$(function(){
  var role = ($('body').attr('data-role') || '').toLowerCase();
  var isAdmin = (role === 'admin');

  var $buy = $('.buy-btn');
  var sold = ($buy.attr('data-sold') === 'Y');

  // 초기 상태에서 판매완료 + 비관리자 → 버튼 비활성화
  if(sold && !isAdmin){
    $buy.addClass('disabled')
        .attr('aria-disabled','true')
       
        .text('구매완료');
  }

  // 클릭 이벤트: 여기서 알람 → 차단
  $(document).on('click', '.buy-btn', function(e){
    var s = ($(this).attr('data-sold') === 'Y');
    if(s && !isAdmin){
      e.preventDefault();
      e.stopPropagation();
      alert('이미 판매(구매완료)된 상품입니다.');
      return false; // 이 줄이 핵심: 네비게이션 막기
    }
  });
});
(function(){
	  var prodNo = '${product.prodNo}';  // ← 상세 JSP에서 쓰는 모델명에 맞춰 변경 (예: ${p.prodNo})
	  if(!prodNo) return;

	  function getCookie(name){
	    var m = document.cookie.match(new RegExp('(?:^|;\\s*)'+name+'=([^;]*)'));
	    return m ? decodeURIComponent(m[1].replace(/\+/g, '%20')) : '';
	  }
	  function setCookie(name, value, days){
	    var sec = days*24*60*60;
	    document.cookie = name + '=' + encodeURIComponent(value)
	                    + '; path=/; max-age=' + sec;
	  }

	  var raw = getCookie('history');            // "10270,10269,..." 형태
	  var arr = raw ? raw.split(',').filter(Boolean) : [];
	  // 중복 제거 후 맨 앞에 현재 상품 추가
	  arr = arr.filter(function(v){ return v !== String(prodNo); });
	  arr.unshift(String(prodNo));
	  // 최대 20개만 유지
	  if(arr.length > 20) arr = arr.slice(0, 20);

	  setCookie('history', arr.join(','), 30);   // 30일 보관
	})();
</script>

</body>
</html>
