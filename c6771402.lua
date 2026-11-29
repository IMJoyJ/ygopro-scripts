--秋
local s,id,o=GetID()
-- 初始化卡片效果，开启指示物放置许可、注册场地区域卡名变更以及场地魔法发动（e1）、放置指示物（e2）、战阶开始替换场地魔法并转移指示物（e3）与墓地代破（e5）效果。
function s.initial_effect(c)
	c:EnableCounterPermit(0x6e)
	-- 注册永续效果，使这张卡在场地区域存在期间卡名视为卡号97254001的同名卡。
	aux.EnableChangeCode(c,97254001,LOCATION_FZONE)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，自己主要阶段才能发动。给这张卡放置对方手卡数量的指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(s.cttg)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)
	-- ②：战斗阶段开始时才能发动。从自己的手卡·卡组·墓地把「秋」以外的1张可以放置该指示物的场地魔法卡在自己的场地区域表侧表示放置。这个效果把场上的这张卡送去墓地时这张卡有指示物放置的场合，再把那个数量的指示物给那张放置的卡放置。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e3:SetTarget(s.settg)
	e3:SetOperation(s.setop)
	c:RegisterEffect(e3)
	-- ③：场地区域的卡被效果破坏的场合，可以作为代替把墓地的这张卡除外。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EFFECT_DESTROY_REPLACE)
	e5:SetRange(LOCATION_GRAVE)
	e5:SetTarget(s.reptg)
	e5:SetValue(s.repval)
	e5:SetOperation(s.repop)
	c:RegisterEffect(e5)
end
s.counter_add_list={0x6e}
s.mentioned_counter={
	[0x6e]=true,
}
-- ①效果的发动条件检查，确认对方手卡数量大于0。
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡中是否存在至少1张卡。
	if chk==0 then return Duel.GetMatchingGroupCount(aux.TRUE,1-tp,LOCATION_HAND,0,nil)>0 end
end
-- ①效果的处理函数，统计对方手卡数量并在自身上放置相同数量的指示物。
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方手卡的卡片总数。
	local ct=Duel.GetMatchingGroupCount(aux.TRUE,1-tp,LOCATION_HAND,0,nil)
	if ct>0 then
		c:AddCounter(0x6e,ct)
	end
end
-- 过滤同名卡以外、可以放置该指示物且可在自己场上表侧表示放置的场地魔法卡。
function s.stfilter(c,tp)
	return not c:IsCode(id) and c:IsCanHaveCounter(0x6e) and c:IsType(TYPE_FIELD) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
-- ②效果的发动条件检查，确认手卡·卡组·墓地存在可放置到场上的场地魔法卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡·卡组·墓地是否存在至少1张符合条件的场地魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp) end
end
-- ②效果的处理函数，选出目标场地魔法卡替换己方当前场地魔法并转移自身原有指示物。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示消息，引导玩家选择要放置到场上的场地魔法卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 从自己手卡·卡组·墓地（受王家长眠之谷效果过滤）选择1张符合条件的场地魔法卡。
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.stfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
	if tc then
		-- 获取自己场地区域当前存在的场地魔法卡。
		local fc=Duel.GetFieldCard(tp,LOCATION_SZONE,5)
		local ct=0
		if fc then
			if fc==e:GetHandler() and fc:GetCounter(0x6e)>0 then
				ct=fc:GetCounter(0x6e)
			end
			-- 以规则原因将原本位于自己场地区域的卡送去墓地以腾出场地区域。
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 中断当前效果处理，使送去墓地与后续放置到场上的动作视为不同时处理。
			Duel.BreakEffect()
		end
		-- 将选中的场地魔法卡以表侧表示放置到自己的场地区域并立刻适用其效果。
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		if ct>0 and tc:IsCanAddCounter(0x6e,ct) then
			tc:AddCounter(0x6e,ct)
		end
	end
end
-- 过滤位于场地区域、因效果即将被破坏且非被代破的卡。
function s.repfilter(c)
	return c:IsLocation(LOCATION_FZONE) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ③效果的代替破坏检查与选择，确认自身可除外且存在符合条件的场地区卡，并询问玩家是否适用代破。
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
	-- 弹窗询问玩家是否发动墓地这张卡的代替破坏效果。
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- 返回目标卡是否符合本效果的代替破坏适用条件。
function s.repval(e,c)
	return s.repfilter(c)
end
-- ③效果的代替破坏执行函数，将墓地的这张卡除外。
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 将墓地的这张卡以表侧表示效果除外作为代替破坏的处理。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end
