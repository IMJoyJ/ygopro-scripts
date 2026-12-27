--ヴェルスパーダ・パラディオン
-- 效果：
-- 包含「圣像骑士」怪兽的效果怪兽2只
-- ①：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。
-- ②：这张卡所连接区的怪兽不能攻击。
-- ③：1回合1次，这张卡所连接区有效果怪兽特殊召唤的场合，以这张卡以外的自己或者对方的主要怪兽区域1只怪兽为对象才能发动。那只怪兽的位置向其他的主要怪兽区域移动（不能向从那只怪兽来看的对方场上移动）。
function c39528955.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张卡添加连接召唤手续：使用2只以上效果怪兽（TYPE_EFFECT）作为连接素材，且必须通过matcheck额外校验素材组条件。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),2,99,c39528955.matcheck)
	-- 对应效果原文：「①：这张卡的攻击力上升这张卡所连接区的怪兽的原本攻击力数值。」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c39528955.atkval)
	c:RegisterEffect(e1)
	-- 对应效果原文：「②：这张卡所连接区的怪兽不能攻击。」
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(c39528955.atklimit)
	c:RegisterEffect(e2)
	-- 对应效果原文：「③：1回合1次，这张卡所连接区有效果怪兽特殊召唤的场合，以这张卡以外的自己或者对方的主要怪兽区域1只怪兽为对象才能发动。那只怪兽的位置向其他的主要怪兽区域移动（不能向从那只怪兽来看的对方场上移动）。」
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(39528955,0))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c39528955.seqcon)
	e3:SetTarget(c39528955.seqtg)
	e3:SetOperation(c39528955.seqop)
	c:RegisterEffect(e3)
end
-- 连接素材组校验函数：确认连接素材中至少包含1只卡名含有「圣像骑士」（setcode 0x116）的怪兽，对应「包含「圣像骑士」怪兽的效果怪兽2只」。
function c39528955.matcheck(g)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x116)
end
-- ①效果的攻击力加成计算函数：获取这张卡所连接区的所有表侧表示怪兽，返回其原本攻击力（GetBaseAttack）的总和。
function c39528955.atkval(e,c)
	local g=e:GetHandler():GetLinkedGroup():Filter(Card.IsFaceup,nil)
	return g:GetSum(Card.GetBaseAttack)
end
-- ②效果的攻击限制对象判定函数：若怪兽c处于这张卡所连接区的卡片组内，则禁止其攻击。
function c39528955.atklimit(e,c)
	return e:GetHandler():GetLinkedGroup():IsContains(c)
end
-- ③效果的触发事件过滤函数：判断特殊召唤成功的怪兽c是否为效果怪兽（TYPE_EFFECT）且包含在当前所连接区卡片组lg内（依赖seqcon传入的实时lg，若怪兽特召后立即离场会漏判）。
function c39528955.seqcfilter(c,tp,lg)
	return c:IsType(TYPE_EFFECT) and lg:IsContains(c)
end
-- ③效果的发动条件函数：获取这张卡当前所连接区的卡片组lg，检查本次特殊召唤事件组eg中是否存在满足seqcfilter条件的怪兽（存在漏触发缺陷，见第50行诊断）。
function c39528955.seqcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷 / YGO396】连接端召唤诱发条件仅通过 e:GetHandler():GetLinkedGroup() 获取当前仍在连接区的怪兽并检查 eg。由于 e3 是带 EFFECT_FLAG_DELAY 的诱发选发效果，若效果怪兽特殊召唤到连接区后在时点结算前立即离场（如「彼岸」怪兽自爆等场景），该怪兽已不在 GetLinkedGroup() 中，会导致本效果错误漏触发（参见 ygopro-scripts #1051）。正确思路应配合 GetLinkedZone 与怪兽离场前的 GetPreviousSequence / GetPreviousLocation / GetPreviousControler 进行位运算判定。
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c39528955.seqcfilter,1,nil,tp,lg)
end
-- ③效果的对象过滤函数：获取怪兽c的当前控制者，要求其处于主要怪兽区域（序号<5）且该控制者自己场上仍有空余的主要怪兽区域可供移动。
function c39528955.seqfilter(c)
	local tp=c:GetControler()
	-- 判定怪兽c位于主要怪兽区域（GetSequence()<5，排除额外怪兽区5和6），并且其当前控制者场上存在至少1个空余主要怪兽区域（使用PLAYER_NONE与0检查纯空位）。
	return c:GetSequence()<5 and Duel.GetLocationCount(tp,LOCATION_MZONE,PLAYER_NONE,0)>0
end
-- ③效果的对象选择与发动检查函数：在双方主要怪兽区域中排除这张卡自身，选择1只满足seqfilter条件（有空位可移动）的怪兽作为对象。
function c39528955.seqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c39528955.seqfilter(chkc) and chkc~=c end
	-- chk==0发动前检查：确认双方主要怪兽区域除这张卡自身外存在至少1只符合seqfilter条件的可移动怪兽。
	if chk==0 then return Duel.IsExistingTarget(c39528955.seqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c) end
	-- 向自己发送选择提示信息：请选择要移动的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(39528955,1))  --"请选择要移动的怪兽"
	-- 让自己在双方主要怪兽区域中排除这张卡自身，选择1只符合seqfilter条件的怪兽作为对象。
	Duel.SelectTarget(tp,c39528955.seqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c)
end
-- ③效果的处理函数：获取对象怪兽tc及其控制者ttp，校验tc仍与本效果有联系、不受免疫阻挡且其控制者主要怪兽区域仍有空位后，提示选择移动目标位置并执行移动。
function c39528955.seqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	local ttp=tc:GetControler()
	if not tc:IsRelateToEffect(e) or tc:IsImmuneToEffect(e)
		-- 检查对象怪兽的控制者主要怪兽区域当前是否已没有空余格子，若无空位则中止处理。
		or Duel.GetLocationCount(ttp,LOCATION_MZONE,PLAYER_NONE,0)<=0 then return end
	local p1,p2
	if tc:IsControler(tp) then
		p1=LOCATION_MZONE
		p2=0
	else
		p1=0
		p2=LOCATION_MZONE
	end
	-- 向自己发送选择提示信息：请选择要移动到的位置（HINTMSG_TOZONE）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)  --"请选择要移动到的位置"
	-- 调用Duel.SelectDisableField让玩家从指定玩家的可用主要怪兽区域中选择1个空格标记，并通过math.log(...,2)换算为对应的格子序号seq。
	local seq=math.log(Duel.SelectDisableField(tp,1,p1,p2,0),2)
	if tc:IsControler(1-tp) then seq=seq-16 end
	-- 将对象怪兽tc移动到同侧场地选定的新格子序号seq。
	Duel.MoveSequence(tc,seq)
end
