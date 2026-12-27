--ベアルクティ－ミクタナス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段，从手卡把这张卡以外的1只7星以上的怪兽解放才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己若非持有等级的怪兽则不能特殊召唤。
-- ②：这张卡特殊召唤成功的场合，以「北极天熊-小黑熊」以外的自己墓地1只「北极天熊」怪兽为对象才能发动。那只怪兽加入手卡。
-- 【静态误报 / YGO253】脚本在第 7 行调用 aux.AddUrsarcticSpSummonEffect(c) 封装了①效果（包含双方主要阶段从手卡解放1只7星以上怪兽的 Cost、特殊召唤及回合内非持有等级怪兽特召限制）；静态分析引擎未穿透展开 utility.lua 中的辅助函数导致误报。
function c55936191.initial_effect(c)
	-- 调用北极天熊通用辅助函数 aux.AddUrsarcticSpSummonEffect(c)，注册①效果：自己·对方的主要阶段，从手卡把这张卡以外的1只7星以上的怪兽解放才能发动，这张卡从手卡特殊召唤，发动后直到回合结束时自己若非持有等级的怪兽则不能特殊召唤。
	local e1=aux.AddUrsarcticSpSummonEffect(c)
	e1:SetDescription(aux.Stringid(55936191,0))
	e1:SetCountLimit(1,55936191)
	-- ②：这张卡特殊召唤成功的场合，以「北极天熊-小黑熊」以外的自己墓地1只「北极天熊」怪兽为对象才能发动。那只怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55936191,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,55936192)
	e2:SetTarget(c55936191.thtg)
	e2:SetOperation(c55936191.thop)
	c:RegisterEffect(e2)
end
-- 过滤函数：判断卡片是否为属于「北极天熊」(0x163)字段、类型为怪兽、卡号不是自身(55936191)且可以加入手卡的卡
function c55936191.thfilter(c)
	return c:IsSetCard(0x163) and c:IsType(TYPE_MONSTER) and not c:IsCode(55936191) and c:IsAbleToHand()
end
-- ②效果取对象函数：校验自己墓地存在满足 thfilter 的怪兽，选取1只作为对象并设置加入手卡的操作信息
function c55936191.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c55936191.thfilter(chkc) end
	-- 发动前检查自己墓地是否存在至少1只可作为对象的「北极天熊-小黑熊」以外的「北极天熊」怪兽
	if chk==0 then return Duel.IsExistingTarget(c55936191.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1只满足 thfilter 条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c55936191.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置连锁操作信息：预计将所选1只怪兽加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果处理：确认对象怪兽仍与效果相关联后，将其加入自己手卡
function c55936191.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将目标怪兽返回其持有者的手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
