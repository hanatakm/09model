<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>상품 관리</title>

  <link rel="stylesheet" href="<c:url value='/css/admin.css'/>" type="text/css">
  <script src="https://code.jquery.com/jquery-2.1.4.min.js"></script>
</head>

<!-- [CHANGED] JS에서 로그인 여부를 읽을 수 있도록 data-login 속성 추가 -->
<body data-login="${not empty sessionScope.user}">

<!-- 로그인 체크는 유지 -->
<c:if test="${empty sessionScope.user}">
  <c:redirect url="/user/loginView.jsp"/>
</c:if>

<!-- 검색/조건 -->
<form id="searchForm" method="get" action="<c:url value='/product/listProduct'/>">
  <input type="hidden" name="menu" value="${empty param.menu ? 'manage' : param.menu}"/>
  <input type="hidden" name="currentPage" value="${empty param.currentPage ? 1 : param.currentPage}"/>
  <input type="hidden" name="pageSize" value="${empty param.pageSize ? 10 : param.pageSize}"/>

  <select name="searchCondition">
    <option value="0" ${param.searchCondition=='0'?'selected':''}>상품번호</option>
    <option value="1" ${param.searchCondition=='1'?'selected':''}>상품명</option>
    <option value="2" ${param.searchCondition=='2'?'selected':''}>상품가격</option>
  </select>
  <input type="text" name="searchKeyword" value="${fn:escapeXml(param.searchKeyword)}" style="width:200px"/>
  <button type="button" id="btnSearch" class="ct_btn01">검색</button>
</form>

<!-- 요약 -->
<div class="ct_write01" style="margin-top:8px;">
  전체 <strong>${resultPage.totalCount}</strong> 건수, 현재 <strong>${resultPage.currentPage}</strong> 페이지
</div>

<!-- 목록 -->
<table width="100%" border="0" cellspacing="0" cellpadding="0" style="margin-top:10px;">
  <tr class="ct_list_b">
    <td width="70"  align="center">No</td>
    <td class="ct_line02"></td>

    <td width="160" align="center">상품번호</td>
    <td class="ct_line02"></td>

    <td align="center">상품명</td>
    <td class="ct_line02"></td>

    <td width="140" align="center">가격</td>
    <td class="ct_line02"></td>

    <td width="170" align="center">등록일</td>
    <td class="ct_line02"></td>

    <!-- 현상태(배송하기 포함) -->
    <td width="220" align="center">현재상태</td>
  </tr>
  <!-- 구분선 : (컬럼 6개 → 셀+구분선 = 11) -->
  <tr><td colspan="11" bgcolor="808285" height="1"></td></tr>

  <!-- [REMOVED] 아래 중복 forEach 블록 시작부 및 내부 전체를 삭제했습니다. 
       (같은 map.list를 두 번 돌면서 행이 중복 렌더링되던 원인) -->

  <!-- [CHANGED] 단일 forEach로 통합 + varStatus 사용 -->
  <c:forEach var="p" items="${map.list}" varStatus="st">

    <!-- [ADDED] 역순 No 계산(안정): totalCount - ((currentPage-1)*pageSize) - st.index -->
    <c:set var="rowNo" value="${resultPage.totalCount - ((resultPage.currentPage-1) * (empty param.pageSize ? 10 : param.pageSize)) - st.index}" />

    <!-- [ADDED] code/role 정규화 (대소문자·공백 케어) -->
    <c:set var="codeRaw" value="${empty p.tranCode ? '' : p.tranCode}"/>
    <c:set var="code"    value="${empty codeRaw ? '' : fn:toUpperCase(fn:trim(codeRaw))}"/>
    <c:set var="role"    value="${sessionScope.user != null ? fn:toLowerCase(sessionScope.user.role) : ''}"/>

    <!-- [ADDED] 액션 URL 사전 생성 -->
    <c:url var="shipUrl" value="/purchase/updateTranCodeByProd">
      <c:param name="prodNo"   value="${p.prodNo}"/>
      <c:param name="tranCode" value="DLV"/>
      <c:param name="menu"     value="${param.menu}"/>
      <c:param name="page"     value="${resultPage.currentPage}"/>
    </c:url>
    <c:url var="arriveUrl" value="/purchase/updateTranCodeByProd">
      <c:param name="prodNo"   value="${p.prodNo}"/>
      <c:param name="tranCode" value="CMP"/>
      <c:param name="menu"     value="${param.menu}"/>
      <c:param name="page"     value="${resultPage.currentPage}"/>
    </c:url>

    <!-- [CHANGED] 행 렌더 (중복 없음) -->
    <tr class="ct_list_pop" data-goto="productDetail" data-id="${p.prodNo}">
      <td align="center">${rowNo}</td>
      <td class="ct_line02"></td>

      <td align="left">${p.prodNo}</td>
      <td class="ct_line02"></td>

      <td align="left">${fn:escapeXml(p.prodName)}</td>
      <td class="ct_line02"></td>

      <td align="right">${p.price}</td>
      <td class="ct_line02"></td>

      <td align="center">${p.regDate}</td>
      <td class="ct_line02"></td>

      <!-- 현재상태 -->
      <td align="center">
        <c:choose>
          <c:when test="${code=='ODR' or code=='ORD' or code=='001' or code=='1'}">
            구매완료
            <c:if test="${param.menu=='manage'}">
              &nbsp;&nbsp;<span class="ct_btn"><a href="${shipUrl}">배송하기</a></span>
            </c:if>
          </c:when>

          <c:when test="${code=='DLV' or code=='002' or code=='2'}">
            배송중
            <c:if test="${role ne 'admin' and not empty sessionScope.user}">
              &nbsp;&nbsp;<span class="ct_btn"><a href="${arriveUrl}">물품도착</a></span>
            </c:if>
          </c:when>

          <c:when test="${code=='CMP' or code=='003' or code=='3'}">
            배송완료
          </c:when>

          <c:otherwise>
            판매중
          </c:otherwise>
        </c:choose>
      </td>
    </tr>

    <tr><td colspan="11" bgcolor="D6D7D6" height="1"></td></tr>
  </c:forEach>

  <c:if test="${empty map.list}">
    <tr class="ct_list_no"><td colspan="11" align="center">데이터가 없습니다.</td></tr>
  </c:if>
</table>

<!-- 페이징 : Page 클래스 규칙(begin/end/max) 사용 -->
<div class="pagination" style="margin-top:10px; text-align:center;">
  <c:if test="${resultPage.beginUnitPage > 1}">
    <a href="#" data-page="${resultPage.beginUnitPage - 1}">이전</a>
  </c:if>

  <c:forEach var="i" begin="${resultPage.beginUnitPage}" end="${resultPage.endUnitPage}">
    <a href="#" class="${i==resultPage.currentPage?'is-active':''}" data-page="${i}">[${i}]</a>
    &nbsp;
  </c:forEach>

  <c:if test="${resultPage.endUnitPage < resultPage.maxPage}">
    <a href="#" data-page="${resultPage.endUnitPage + 1}">다음</a>
  </c:if>
</div>

<!-- 상세 이동용 폼 (GET) -->
<form id="navFormProduct" method="get" data-detail="<c:url value='/product/getProduct'/>">
  <input type="hidden" name="prodNo"/>
</form>

<script>
$(function(){  // DOM ready

  // [CHANGED] body의 data-login 값을 실제로 읽어 사용
  var isLoginAttr = $('body').data('login');
  var isLogin = (isLoginAttr === true || isLoginAttr === 'true');

  // 검색 버튼
  $('#btnSearch').on('click', function(e){
    e.preventDefault();

    if(!isLogin){
      alert('로그인이 필요합니다.');
      window.location.href = '<c:url value="/user/loginView.jsp"/>';
      return false;
    }

    $('#searchForm')
      .attr({action:'<c:url value="/product/listProduct"/>', method:'get'})
      .trigger('submit');
  });

  // 페이징
  $(document).on('click','[data-page]', function(e){
    e.preventDefault();
    var p = $(this).data('page');
    $('#searchForm').find('[name="currentPage"]').val(p).end().trigger('submit');
  });

  // 행 클릭 → 상세
  $(document).on('click','[data-goto="productDetail"]', function(){
    var prodNo = $(this).data('id');
    var $f = $('#navFormProduct');
    $f.find('[name="prodNo"]').val(prodNo);
    $f.attr({action: $f.data('detail'), method:'get'}).trigger('submit');
  });

});
</script>
</body>
</html>
