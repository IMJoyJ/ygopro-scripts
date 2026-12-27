--ベアルクティ－メガタナス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段，从手卡把这张卡以外的1只7星以上的怪兽解放才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己若非持有等级的怪兽则不能特殊召唤。
-- ②：自己场上有其他的「北极天熊」怪兽存在的状态，这张卡特殊召唤成功的场合，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽变成里侧守备表示。
-- 【静态误报 / YGO253】脚本在第 7 行调用 aux.AddUrsarcticSpSummonEffect(c) 封装了①效果（包含双方主要阶段从手卡解放1只7星以上怪兽的 Cost、特殊召唤及回合内非持有等级怪兽特召限制）；静态分析引擎未穿透展开 utility.lua 中的辅助函数导致误报。
function c54700519.initial_effect(c)
	-- 调用北极天熊通用辅助函数 aux.AddUrsarcticSpSummonEffect(c)，注册①效果：自己·对方的主要阶段，从手卡把这张卡以外的1只7星以上的怪兽解放才能发动，这张卡从手卡特殊召唤，发动后直到回合结束时自己若非持有等级的怪兽则不能特殊召唤。
	local e1=aux.AddUrsarcticSpSummonEffect(c)
	e1:SetDescription(aux.Stringid(54700519,0))
	e1:SetCountLimit(1,54700519)
	-- ②：自己场上有其他的「北极天熊」怪兽存在的状态，这张卡特殊召唤成功的场合，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽变成里侧守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(54700519,1))
	e2:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,54700520)
	e2:SetCondition(c54700519.poscon)
	e2:SetTarget(c54700519.postg)
	e2:SetOperation(c54700519.posop)
	c:RegisterEffect(e2)
end
-- 过滤函数：判断卡片是否为表侧表示且属于「北极天熊」(0x163)字段的怪兽
function c54700519.confilter(c)
	return c:IsFaceup() and c:IsSetCard(0x163)
end
-- ②效果发动条件：检查自己怪兽区是否存在这张卡以外的满足 confilter 条件的「北极天熊」怪兽
function c54700519.poscon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自己怪兽区是否存在至少1只除自身（e:GetHandler()）外的表侧表示「北极天熊」怪兽
	return Duel.IsExistingMatchingCard(c54700519.confilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- 过滤函数：判断怪兽是否为表侧表示且可以变成里侧表示
function c54700519.posfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
-- ②效果取对象函数：校验对方场上存在可变为里侧守备表示的表侧怪兽，选取1只作为对象并设置改变表示形式的操作信息
function c54700519.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c54700519.posfilter(chkc) end
	-- 发动前检查对方怪兽区是否存在至少1只可作为对象且能转成里侧表示的表侧怪兽
	if chk==0 then return Duel.IsExistingTarget(c54700519.posfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示：请选择要改变表示形式的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 从对方怪兽区选择1只满足 posfilter 条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c54700519.posfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置连锁操作信息：预计改变所选1只怪兽的表示形式
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
-- ②效果处理：确认对象怪兽仍与效果相关联后，将其表示形式变为里侧守备表示
function c54700519.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽的表示形式变更为里侧守备表示（POS_FACEDOWN_DEFENSE）
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
	end
end
