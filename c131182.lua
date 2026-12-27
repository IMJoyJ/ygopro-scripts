--ミラクル・フリッパー
-- 效果：
-- 「奇迹反转士」在自己场上存在的场合，这张卡不能召唤·反转召唤·特殊召唤。只要这张卡在场上表侧表示存在，对方不能选择其他的表侧表示的怪兽作为攻击对象。这张卡被战斗破坏的场合，这张卡在对方场上特殊召唤。这张卡被魔法·陷阱的效果破坏的场合，把对方场上1只怪兽破坏。
function c131182.initial_effect(c)
	-- 「奇迹反转士」在自己场上存在的场合，这张卡不能召唤·反转召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetCondition(c131182.excon)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	c:RegisterEffect(e2)
	-- 「奇迹反转士」在自己场上存在的场合，这张卡不能特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_SPSUMMON_CONDITION)
	e3:SetValue(c131182.splimit)
	c:RegisterEffect(e3)
	-- 只要这张卡在场上表侧表示存在，对方不能选择其他的表侧表示的怪兽作为攻击对象。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(0,LOCATION_MZONE)
	e4:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e4:SetValue(c131182.atlimit)
	c:RegisterEffect(e4)
	-- 这张卡被战斗破坏的场合，登记标记以便在战斗阶段结束时触发在对方场上特殊召唤的效果（缺陷：e5未设置EFFECT_FLAG_CANNOT_DISABLE，处于无效状态时会被阻止触发而漏注册标记）。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	-- 【脚本缺陷/YGO344】e5是EVENT_BATTLE_DESTROYED的连续标记登记器，缺少SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。依据ocgcore(effect.cpp:353)，当phandler==owner且处于STATUS_DISABLED状态时未带该标志的e5会返回FALSE而不执行battleop，导致漏注册FlagEffect、后续战斗阶段结束时的强制特殊召唤效果e6无法发动；应补上e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
	e5:SetCode(EVENT_BATTLE_DESTROYED)
	e5:SetOperation(c131182.battleop)
	c:RegisterEffect(e5)
	-- 这张卡被战斗破坏的场合，这张卡在对方场上特殊召唤。（在战斗阶段结束步骤发动的诱发必发效果，依赖e5打下的131182标记）
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(131182,0))  --"特殊召唤"
	e6:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e6:SetRange(0xff)
	e6:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e6:SetCountLimit(1)
	e6:SetCondition(c131182.spcon)
	e6:SetTarget(c131182.sptg)
	e6:SetOperation(c131182.spop)
	c:RegisterEffect(e6)
	-- 这张卡被魔法·陷阱的效果破坏的场合，把对方场上1只怪兽破坏。
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(131182,1))  --"对方场上1只怪兽破坏"
	e7:SetCategory(CATEGORY_DESTROY)
	e7:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e7:SetCode(EVENT_DESTROYED)
	e7:SetCondition(c131182.descon)
	e7:SetTarget(c131182.destg)
	e7:SetOperation(c131182.desop)
	c:RegisterEffect(e7)
end
-- 过滤函数：筛选场上表侧表示且卡号为131182（「奇迹反转士」）的卡。
function c131182.exfilter(c)
	return c:IsFaceup() and c:IsCode(131182)
end
-- 判断自身控制者场上是否已存在表侧表示的「奇迹反转士」。
function c131182.excon(e)
	local c=e:GetHandler()
	-- 检查自身控制者场上（LOCATION_ONFIELD）是否存在至少1张满足exfilter条件的卡（表侧表示的「奇迹反转士」）。
	return Duel.IsExistingMatchingCard(c131182.exfilter,c:GetControler(),LOCATION_ONFIELD,0,1,nil)
end
-- 特殊召唤限制函数：若目标特殊召唤场地（tgp）的场上已存在表侧表示的「奇迹反转士」，则返回false禁止特殊召唤。
function c131182.splimit(e,se,sp,st,spos,tgp)
	-- 检查目标场地玩家tgp场上是否存在表侧表示的「奇迹反转士」，取反后作为能否特殊召唤的结果。
	return not Duel.IsExistingMatchingCard(c131182.exfilter,tgp,LOCATION_ONFIELD,0,1,nil)
end
-- 攻击对象限制函数：返回c为表侧表示且不是自身（e:GetHandler()），禁止对方选择其他表侧表示怪兽作为攻击对象。
function c131182.atlimit(e,c)
	return c:IsFaceup() and c~=e:GetHandler()
end
-- 战斗破坏标记操作：给自身注册持续到当前战斗阶段结束且离场即重置的131182标记，用于触发e6（注意：因e5缺EFFECT_FLAG_CANNOT_DISABLE，自身处于无效状态时该函数可能不会执行）。
function c131182.battleop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(131182,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE,0,1)
end
-- e6的发动条件：检查自身是否带有e5注册的131182标记。
function c131182.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(131182)~=0
end
-- e6的target函数：登记将自身特殊召唤的操作信息。
function c131182.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎声明本次效果将对自身执行CATEGORY_SPECIAL_SUMMON操作（count=1）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- e6的处理函数：若自身仍与当前效果有关联，则将其特殊召唤到对方场上。
function c131182.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 由自己（tp）将自身表侧表示（POS_FACEUP）特殊召唤到对方场上（1-tp）。
		Duel.SpecialSummon(e:GetHandler(),0,tp,1-tp,false,false,POS_FACEUP)
	end
end
-- e7的发动条件：破坏原因包含效果破坏（REASON_EFFECT）且导致破坏的效果类型包含魔法或陷阱。
function c131182.descon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT)~=0 and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
-- e7的target函数：选取对方怪兽区1只怪兽作为破坏对象并登记操作信息。
function c131182.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	if chk==0 then return true end
	-- 向玩家提示“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择对方怪兽区1只怪兽并设为本次连锁的效果对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
	-- 向引擎声明本次效果将对选中的目标卡组g执行CATEGORY_DESTROY操作。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- e7的处理函数：获取选中的目标怪兽，若仍与本效果有关联则将其破坏。
function c131182.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第一个对象卡。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果破坏（REASON_EFFECT）的方式破坏目标怪兽tc。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
