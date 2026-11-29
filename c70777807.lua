--キャッスル・オブ・ヴァンパイア
local s,id,o=GetID()
-- 初始化卡片效果，注册发动时特召并赋予抗性（e1）、特召怪兽离场时自毁（e2）、自身表侧离场时破坏己方全场并扣血（e3）以及在场标记（e4）的效果。
function s.initial_effect(c)
	-- ①：从自己的卡组·墓地把1只暗属性·不死族怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 用这张卡的①的效果特殊召唤的怪兽从场上离开的场合，这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetCondition(s.descon)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ②：表侧表示的这张卡从场上离开的场合发动。自己场上的卡全部破坏，自己受到破坏的卡数量×400的伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetCondition(s.descon2)
	e3:SetTarget(s.destg2)
	e3:SetOperation(s.desop2)
	c:RegisterEffect(e3)
	-- 用于标记这张卡在魔法与陷阱区域表侧表示存在（供①效果赋予的抗性条件判定使用）。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(id)
	e4:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e4)
end
-- 过滤暗属性·不死族且满足特殊召唤条件的怪兽。
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_ZOMBIE) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的发动条件检查与操作信息登记，确认怪兽区有空位且卡组或墓地存在目标怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查卡组或墓地是否存在至少1只可特殊召唤的暗属性·不死族怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向引擎登记此效果将从卡组·墓地特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ①效果的处理函数，特召1只暗属性·不死族怪兽，并建立持续关联以赋予其对非暗属性怪兽发动效果的抗性。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 再次确认自己主要怪兽区仍有空位，若无则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送提示消息，引导玩家选择要特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组·墓地（受王家长眠之谷效果过滤）选择1只暗属性·不死族怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上，并判断是否召唤成功。
		if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
			and c:IsRelateToChain() and tc:IsFaceup() then
			c:SetCardTarget(tc)
			-- 只要用这个效果特殊召唤的怪兽以及这张卡在场上表侧表示存在，那只怪兽不受暗属性以外的怪兽发动的效果影响。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_IMMUNE_EFFECT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCondition(s.efcon)
			e1:SetValue(s.efilter)
			e1:SetLabel(c:GetFieldID())
			e1:SetLabelObject(c)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
-- 检查离场的卡片组中是否包含这张卡通过①效果持续关联特殊召唤的怪兽。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	return tc and eg:IsContains(tc)
end
-- 联动自毁处理函数，将这张卡破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因破坏这张卡自身。
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
-- 检查抗性效果是否依然适用：确认源卡片仍在魔陷区表侧存在且FieldID未因离场而重置。
function s.efcon(e,tp,eg,ep,ev,re,r,rp)
	local fc=e:GetLabelObject()
	return fc:IsHasEffect(id) and fc:GetFieldID()==e:GetLabel()
end
-- 抗性过滤函数：判定来犯效果是否为自身以外的怪兽所发动、且其属性不为暗属性。
function s.efilter(e,te)
	local tc=te:GetOwner()
	if not tc or tc==e:GetHandler() or not te:IsActiveType(TYPE_MONSTER) or not te:IsActivated() then return false end
	-- 获取当前正在处理的连锁总层数，以便遍历检索触发效果的连锁信息。
	local ct=Duel.GetCurrentChain()
	for i=1,ct do
		-- 获取第i个连锁的效果及该效果发动时点记录的怪兽属性。
		local ce,attr=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_ATTRIBUTE)
		if ce==te then return attr and attr&ATTRIBUTE_DARK==0 end
	end
	return not te:GetHandler():IsAttribute(ATTRIBUTE_DARK)
end
-- 检查②效果的发动条件：确认这张卡离场前在场上处于表侧表示。
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP)
end
-- ②效果的必发条件返回true，并登记破坏己方场上所有卡及受到伤害的操作信息。
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取自己场上当前存在的所有卡片。
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,0,nil)
	if sg:GetCount()>0 then
		-- 向引擎登记此效果将破坏自己场上全部卡片的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
		-- 向引擎登记自己将受到场上卡片数量×400点伤害的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,sg:GetCount()*400)
	end
end
-- ②效果的处理函数，破坏自己场上所有卡并按实际破坏数量给予自己400倍数的伤害。
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	-- 取得当前自己场上存在的所有卡片组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,0,nil)
	-- 以效果原因破坏自己场上所有卡，并记录实际成功破坏的卡片数量。
	local dam=Duel.Destroy(g,REASON_EFFECT)
	if dam>0 then
		-- 根据实际破坏的卡片数量，以效果伤害形式给予自己每张400点的伤害。
		Duel.Damage(tp,dam*400,REASON_EFFECT)
	end
end
