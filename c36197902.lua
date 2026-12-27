--星遺物の齎す崩界
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从自己的手卡·墓地以及自己场上的表侧表示怪兽之中把1只「星遗物」怪兽除外，以场上1只连接怪兽为对象才能发动。那只怪兽的攻击力上升除外的怪兽的原本攻击力数值。
-- ②：这张卡在墓地存在的状态，自己场上的连接怪兽被战斗或者对方的效果破坏的场合，把这张卡除外才能发动。从自己墓地选1只电子界族连接怪兽特殊召唤。
function c36197902.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：从自己的手卡·墓地以及自己场上的表侧表示怪兽之中把1只「星遗物」怪兽除外，以场上1只连接怪兽为对象才能发动。那只怪兽的攻击力上升除外的怪兽的原本攻击力数值。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetLabel(0)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetCountLimit(1,36197902)
	-- 限制①效果在伤害步骤中只能在伤害计算前发动
	e2:SetCondition(aux.dscon)
	e2:SetCost(c36197902.atkcost)
	e2:SetTarget(c36197902.atktg)
	e2:SetOperation(c36197902.atkop)
	c:RegisterEffect(e2)
	-- ②：这张卡在墓地存在的状态，自己场上的连接怪兽被战斗或者对方的效果破坏的场合，把这张卡除外才能发动。从自己墓地选1只电子界族连接怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(36197902,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,36197903)
	-- 支付②效果的代价：将墓地里的这张卡除外
	e3:SetCost(aux.bfgcost)
	e3:SetCondition(c36197902.spcon)
	e3:SetTarget(c36197902.sptg)
	e3:SetOperation(c36197902.spop)
	c:RegisterEffect(e3)
end
-- ①效果的cost函数：仅将Label设为1以标记经过了cost调用，实际除外操作在target函数中进行
function c36197902.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- ①效果的除外过滤条件：手卡、墓地或场上表侧表示的原本攻击力大于0的「星遗物」怪兽，且假设其除外后场上仍存在可选的连接怪兽对象
function c36197902.cfilter(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0xfe) and c:GetBaseAttack()>0
		and c:IsAbleToRemoveAsCost() and (c:IsFaceup() or not c:IsLocation(LOCATION_MZONE))
		-- 检查假设该「星遗物」怪兽离场后，双方场上是否存在至少1只可成为效果对象的表侧表示连接怪兽
		and Duel.IsExistingMatchingCard(c36197902.filter,0,LOCATION_MZONE,LOCATION_MZONE,1,c,e)
end
-- ①效果的对象过滤条件：表侧表示且可成为本效果对象的连接怪兽
function c36197902.filter(c,e)
	return c:IsFaceup() and c:IsType(TYPE_LINK) and c:IsCanBeEffectTarget(e)
end
-- [真缺陷/YGO304] ①效果的target函数：缺少 if chkc then ... end 对象转移校验分支（如 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() and chkc:IsType(TYPE_LINK) end）；ocgcore 的 field::check_chain_target 调用时传 chk=0 且此时 e:GetLabel() 已重置为 0，会导致任何转移对象效果永远校验失败返回 false
function c36197902.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chk==0 then
		if e:GetLabel()~=1 then return false end
		e:SetLabel(0)
		-- 发动检测：检查自己手卡·墓地·怪兽区域是否存在满足除外条件且不导致无合法对象的「星遗物」怪兽
		return Duel.IsExistingMatchingCard(c36197902.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE,0,1,nil,e)
	end
	e:SetLabel(0)
	-- 向自己玩家发送提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己手卡·墓地·怪兽区域选择1只满足条件的「星遗物」怪兽
	local g=Duel.SelectMatchingCard(tp,c36197902.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE,0,1,1,nil,e)
	-- 以支付代价原因表侧表示除外所选的「星遗物」怪兽
	Duel.Remove(g,POS_FACEUP,REASON_COST)
	e:SetLabelObject(g:GetFirst())
	-- 向自己玩家发送提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方怪兽区域选择1只表侧表示的连接怪兽作为效果对象
	Duel.SelectTarget(tp,c36197902.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e)
end
-- ①效果的operation函数：若本卡与对象怪兽仍有效且记录有除外的怪兽，则使对象怪兽攻击力上升其原本攻击力数值
function c36197902.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的目标连接怪兽
	local tc=Duel.GetFirstTarget()
	local sc=e:GetLabelObject()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) and sc then
		local atk=math.max(sc:GetBaseAttack(),0)
		-- 那只怪兽的攻击力上升除外的怪兽的原本攻击力数值。（注册永久直到离场或翻面的攻击力上升效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
-- ②效果的破坏事件过滤条件：先前为己方场上表侧表示的连接怪兽，且因战斗或对方效果被破坏
function c36197902.cfilter2(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsPreviousPosition(POS_FACEUP) and bit.band(c:GetPreviousTypeOnField(),TYPE_LINK)~=0
		and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
end
-- ②效果的发动条件：被破坏的卡片组中是否存在满足条件的己方连接怪兽
function c36197902.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c36197902.cfilter2,1,nil,tp)
end
-- ②效果的苏生过滤条件：墓地中可特殊召唤的电子界族连接怪兽
function c36197902.spfilter(c,e,tp)
	return c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_LINK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的target函数：检查己方怪兽区域有空格且墓地有可特殊召唤的电子界族连接怪兽
function c36197902.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：己方主要怪兽区域是否有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可特殊召唤的电子界族连接怪兽
		and Duel.IsExistingMatchingCard(c36197902.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记操作信息：从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果的operation函数：从自己墓地选择1只电子界族连接怪兽特殊召唤
function c36197902.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时己方怪兽区域没有可用空格，则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只满足条件的电子界族连接怪兽
	local g=Duel.SelectMatchingCard(tp,c36197902.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选的电子界族连接怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
