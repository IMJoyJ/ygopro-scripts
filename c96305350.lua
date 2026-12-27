--GP－キャプテン・キャリー
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：自己基本分比对方少的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1张「黄金荣耀」陷阱卡加入手卡。
-- ③：这张卡被送去墓地的场合，以从额外卡组特殊召唤的自己场上1只「黄金荣耀」怪兽为对象才能发动。从自己墓地把最多3张「黄金荣耀」卡除外，作为对象的怪兽的攻击力上升除外数量×500。
local s,id,o=GetID()
-- 初始化卡片效果：注册①基本分比对方少时从手卡特殊召唤的起动效果、②/③召唤及特殊召唤成功时检索「黄金荣耀」陷阱卡的效果、④送去墓地时除外墓地卡提升攻击力的效果（卡名①②③效果1回合各能使用1次）
function s.initial_effect(c)
	-- ①：自己基本分比对方少的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合才能发动。从卡组把1张「黄金荣耀」陷阱卡加入手卡。（e3克隆e2并修改事件码为EVENT_SPSUMMON_SUCCESS）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：这张卡被送去墓地的场合，以从额外卡组特殊召唤的自己场上1只「黄金荣耀」怪兽为对象才能发动。从自己墓地把最多3张「黄金荣耀」卡除外，作为对象的怪兽的攻击力上升除外数量×500。（注意：e4:SetCategory 漏写了 CATEGORY_REMOVE，详见第89行诊断注释）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e4:SetTarget(s.atktg)
	e4:SetOperation(s.atkop)
	c:RegisterEffect(e4)
end
-- ①效果发动条件：判断自己当前基本分(LP)是否严格低于对方
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 比较tp与1-tp的基本分数值，返回tp是否少于1-tp
	return Duel.GetLP(tp)<Duel.GetLP(1-tp)
end
-- ①效果发动时检查：确认自己怪兽区有空位且这张卡可从手卡正常特殊召唤
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区可用空位是否大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：预计特殊召唤这张卡1只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果处理：若这张卡仍与效果关联，则将其从手卡以表侧表示特殊召唤
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自身与当前效果关联，则以表侧表示将自身特殊召唤到自己怪兽区
	if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
-- ②效果检索过滤：卡名含有「黄金荣耀」(0x192)的陷阱卡，且能够加入手卡
function s.filter(c)
	return c:IsSetCard(0x192) and c:IsType(TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果发动时检查与登记：确认卡组有满足条件的「黄金荣耀」陷阱卡并登记从卡组加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足s.filter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息：预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：提示玩家从卡组选择1张「黄金荣耀」陷阱卡加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送选择卡片的提示信息（请选择要加入手牌的卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足s.filter的卡
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的卡以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ③效果取对象过滤：表侧表示的「黄金荣耀」(0x192)怪兽，且是从额外卡组特殊召唤的怪兽
function s.afilter(c)
	return c:IsFaceup() and c:IsSetCard(0x192) and c:IsSummonLocation(LOCATION_EXTRA)
end
-- ③效果除外过滤：卡名含有「黄金荣耀」(0x192)且能够被除外的卡
function s.rfilter(c)
	return c:IsSetCard(0x192) and c:IsAbleToRemove()
end
-- ③效果发动时对象检查：确认自己场上存在可作为对象的怪兽且墓地存在至少1张可除外的「黄金荣耀」卡
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.afilter(chkc) end
	-- 检查自己怪兽区是否存在可成为对象且满足s.afilter的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.afilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查自己墓地是否存在至少1张满足s.rfilter的卡
		and Duel.IsExistingMatchingCard(s.rfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送选择表侧表示怪兽的提示信息（请选择表侧表示的卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己怪兽区选择1只满足s.afilter的怪兽并设为当前连锁对象
	Duel.SelectTarget(tp,s.afilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记操作信息：预计从自己墓地把至少1张卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
end
-- ③效果处理：从自己墓地选择1至3张「黄金荣耀」卡表侧除外，若实际成功除外且对象怪兽仍表侧在场则提升其攻击力
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送选择除外卡片的提示信息（请选择要除外的卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1至3张满足s.rfilter的卡
	local g=Duel.SelectMatchingCard(tp,s.rfilter,tp,LOCATION_GRAVE,0,1,3,nil)
	if #g==0 then return end
	-- 【真实缺陷 / YGO402】此处执行 Duel.Remove(g,POS_FACEUP,REASON_EFFECT) 将最多3张「黄金荣耀」卡从墓地除外，且 atktg 中已调用 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)，但 e4:SetCategory(CATEGORY_ATKCHANGE) 漏写了 CATEGORY_REMOVE。影响：依赖 Effect:IsHasCategory(CATEGORY_REMOVE) 的效果或AI检查会漏判。正确思路：将第34行改为 e4:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_REMOVE)。
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_REMOVED)
	local c=e:GetHandler()
	-- 获取当前连锁的唯一对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if ct>0 and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 作为对象的怪兽的攻击力上升除外数量×500。（为tc注册攻击力上升ct*500的EFFECT_UPDATE_ATTACK效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(ct*500)
		tc:RegisterEffect(e1)
	end
end
