--閃刀姫－カメリア
-- 效果：
-- 效果怪兽2只
-- 这张卡不用连接召唤不能从额外卡组特殊召唤，自己对「闪刀姬-卡米丽娅」1回合只能有1次特殊召唤。
-- ①：1回合1次，自己墓地的魔法卡是3张以下的场合才能发动。从卡组把1张「闪刀」卡送去墓地。
-- ②：这张卡被送去墓地的场合，以对方场上1只怪兽为对象才能发动。这张卡在对方场上特殊召唤，作为对象的怪兽送去墓地。这张卡的控制权在这个回合的结束阶段回归原本持有者。
local s,id,o=GetID()
-- 注册本卡全部初始规则与效果：启用洗脑解除检测、设置苏生限制与1回合1次特召限制、定义连接召唤手续，并注册e1特召条件、e2堆墓起动效果、e3遗言换人诱发效果
function s.initial_effect(c)
	-- 启用洗脑解除全局标记，确保结束阶段回归控制权的处理能够正常执行
	Duel.EnableGlobalFlag(GLOBALFLAG_BRAINWASHING_CHECK)
	c:EnableReviveLimit()
	c:SetSPSummonOnce(id)
	-- 【缺陷/YGO318】设置连接召唤手续为「效果怪兽2只」，但素材过滤使用了通用谓词Card.IsType而非素材专用接口Card.IsLinkType；经核查ocgcore源码card::get_link_type()，当怪兽卡位于魔陷区（LOCATION_SZONE）并借由EFFECT_EXTRA_LINK_MATERIAL等效果作为连接素材时，Card.IsType返回魔陷类型导致无法识别其效果怪兽属性，建议改为Card.IsLinkType
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsType,TYPE_EFFECT),2,2)
	-- 这张卡不用连接召唤不能从额外卡组特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetRange(LOCATION_EXTRA)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	-- 设置特殊召唤条件值为aux.linklimit，限定只能通过连接召唤从额外卡组特殊召唤
	e1:SetValue(aux.linklimit)
	c:RegisterEffect(e1)
	-- ①：1回合1次，自己墓地的魔法卡是3张以下的场合才能发动。从卡组把1张「闪刀」卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.tgcon)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	-- ②：这张卡被送去墓地的场合，以对方场上1只怪兽为对象才能发动。这张卡在对方场上特殊召唤，作为对象的怪兽送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果发动条件函数：检查自己墓地的魔法卡是否为3张以下
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地不存在4张及以上的魔法卡（即魔法卡在3张以下）
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,4,nil,TYPE_SPELL)
end
-- 卡组送墓过滤函数：判定是否为可送去墓地的「闪刀」（0x115）卡
function s.filter(c)
	return c:IsSetCard(0x115) and c:IsAbleToGrave()
end
-- ①效果目标检查函数：确认卡组存在可送墓的「闪刀」卡并设置操作信息
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可送去墓地的「闪刀」卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理函数：从卡组选择1张「闪刀」卡送去墓地
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择1张可送去墓地的「闪刀」卡
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选中的「闪刀」卡因效果送去墓地
	Duel.SendtoGrave(g,REASON_EFFECT)
end
-- ②效果目标与对象检查函数：校验并选择对方场上1只可送墓的怪兽，并确认对方怪兽区有空位且自身可特召到对方场上
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsAbleToGrave() end
	local c=e:GetHandler()
	-- 检查对方怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
		-- 检查对方场上是否存在至少1只可作为对象且可送去墓地的怪兽
		and Duel.IsExistingTarget(Card.IsAbleToGrave,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家选择对方场上1只可送去墓地的怪兽作为发动对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToGrave,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	-- 设置操作信息：预计将选中的对方怪兽送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- ②效果处理函数：将自身特召到对方场上、注册结束阶段回归控制权的时点效果，并将对象怪兽送去墓地
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身与当前连锁仍有关联，并将其以表侧表示特殊召唤到对方场上；若未成功特召则终止处理
	if not c:IsRelateToChain() or Duel.SpecialSummon(c,0,tp,1-tp,false,false,POS_FACEUP)==0 then return end
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
	-- 这张卡的控制权在这个回合的结束阶段回归原本持有者。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCondition(s.retcon)
	e1:SetOperation(s.retop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己注册结束阶段使这张卡控制权回归原本持有者的田野永续效果
	Duel.RegisterEffect(e1,tp)
	-- 获取本次连锁指定的对方怪兽对象
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽与当前连锁仍有关联，则因效果将其送去墓地
	if tc:IsRelateToChain() then Duel.SendtoGrave(tc,REASON_EFFECT) end
end
-- 结束阶段回归控制权的条件函数：若这张卡仍带有本次特召的标记则触发回归，否则自行重置该效果
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetFlagEffect(id)>0 then
		return true
	else
		e:Reset()
		return false
	end
end
-- 结束阶段回归控制权的处理函数：临时施加仅针对这张卡的洗脑解除效果并强制刷新场地，随后清除标记并重置临时效果
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这张卡的控制权在这个回合的结束阶段回归原本持有者。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_REMOVE_BRAINWASHING)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetLabelObject(c)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(s.rettg)
	-- 向自己注册临时的洗脑解除田野效果
	Duel.RegisterEffect(e1,tp)
	-- 立刻刷新场地状态，使这张卡的控制权立即回归原本持有者
	Duel.AdjustAll()
	c:ResetFlagEffect(id)
	e1:Reset()
end
-- 临时洗脑解除效果的适用范围函数：仅限定于带有本卡标记的那张卡自身
function s.rettg(e,c)
	return c==e:GetLabelObject() and c:GetFlagEffect(id)>0
end
