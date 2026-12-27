--先手必掌
-- 效果：
-- ①：1回合1次，自己怪兽进行战斗的攻击宣言时才能发动。掷1次骰子，出现的数目的以下效果对那只自己怪兽直到回合结束时适用。相同纵列的怪兽之间进行战斗的攻击宣言时发动的场合，不掷骰子从以下效果选1个。
-- ●1·4：只有1次不会被战斗·效果破坏。
-- ●2·5：攻击力下降500，不受「先手必掌」以外的魔法·陷阱卡发动的效果影响。
-- ●3·6：攻击力上升1000，同1次的战斗阶段中最多2次可以向怪兽攻击。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续陷阱的发动效果e1，以及在自己怪兽进行战斗的攻击宣言时触发的①效果e2
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，自己怪兽进行战斗的攻击宣言时才能发动。掷1次骰子，出现的数目的以下效果对那只自己怪兽直到回合结束时适用。相同纵列的怪兽之间进行战斗的攻击宣言时发动的场合，不掷骰子从以下效果选1个。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DICE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTarget(s.efftg)
	e2:SetOperation(s.effop)
	c:RegisterEffect(e2)
end
-- ①效果的Target函数：获取自己战斗中的怪兽并设为广义对象，判定是否与对方怪兽处于相同纵列并记录到Label（缺陷：条件分支写反了，相同纵列分支设为Label=1即不掷骰子却调用了SetOperationInfo(CATEGORY_DICE)，而else实际需要掷骰子的分支反而漏设CATEGORY_DICE操作信息）
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前正在进行战斗的自己怪兽a和对方怪兽d
	local a,d=Duel.GetBattleMonster(tp)
	if chk==0 then return a end
	-- 将处于战斗中的自己怪兽a记录为当前连锁的广义对象（不取对象）
	Duel.SetTargetCard(a)
	local g=a:GetColumnGroup():Filter(Card.IsLocation,nil,LOCATION_MZONE)
	if d and g:IsContains(d) then
		e:SetLabel(1)
		-- 设置掷1次骰子的操作信息（缺陷：该行位于相同纵列即不掷骰子的Label=1分支内，应移到else的掷骰子分支中，否则对应操作信息与实际处理相反）
		Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
	else
		e:SetLabel(0)
	end
end
-- ①效果的Operation函数：若对象仍在场则按Label选择适用效果或掷1次骰子，再依据点数给该怪兽附加对应的直到回合结束时的效果（缺陷：e1缺少EFFECT_FLAG_SINGLE_RANGE导致SetRange不生效；e3重复调用SetProperty覆盖掉了EFFECT_FLAG_SINGLE_RANGE，导致免疫效果的范围标记丢失）
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取在Target阶段记录的自己战斗怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToChain() then return end
	local d=0
	if e:GetLabel()==1 then
		-- 若与对方怪兽处于相同纵列（Label为1），不掷骰子让玩家从3个选项中选1个并映射为1~3
		d=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2),aux.Stringid(id,3))+1  --"不被破坏/效果免疫/连续攻击"
	else
		-- 非相同纵列场合，由自己掷1次骰子获取1~6的点数结果
		d=Duel.TossDice(tp,1)
	end
	if d==1 or d==4 then
		-- ●1·4：只有1次不会被战斗·效果破坏。（缺陷：e1设置了SetRange(LOCATION_ONFIELD)却未设置EFFECT_FLAG_SINGLE_RANGE，范围限制不生效）
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,4))  --"「先手必掌」1·4效果适用中"
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 设置e1的生效范围为场上（真实缺陷[YGO302]：e1为EFFECT_TYPE_SINGLE且SetProperty仅设了EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_CANNOT_DISABLE，缺少EFFECT_FLAG_SINGLE_RANGE，导致该SetRange不生效；虽因RESETS_STANDARD在离场或变里侧时重置使实际影响有限，但规范写法应补上EFFECT_FLAG_SINGLE_RANGE或移除该行SetRange）
		e1:SetRange(LOCATION_ONFIELD)
		e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT+EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCountLimit(1)
		e1:SetValue(s.indct)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	elseif d==2 or d==5 then
		-- ●2·5：攻击力下降500，
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(-500)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if not tc:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			-- 不受「先手必掌」以外的魔法·陷阱卡发动的效果影响。（缺陷：第71行第二次SetProperty直接覆盖了第68行的EFFECT_FLAG_SINGLE_RANGE，导致该单卡永续免疫效果丢失单卡范围标记）
			local e3=Effect.CreateEffect(c)
			e3:SetDescription(aux.Stringid(id,5))  --"「先手必掌」2·5效果适用中"
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
			-- 设置e3的生效范围为怪兽区域（真实缺陷[YGO302]：虽第68行设置了EFFECT_FLAG_SINGLE_RANGE，但第71行再次调用SetProperty(EFFECT_FLAG_CLIENT_HINT)将其覆盖，ocgcore中后一次SetProperty不会自动合并前值，导致此处SetRange(LOCATION_MZONE)因缺少EFFECT_FLAG_SINGLE_RANGE而不生效）
			e3:SetRange(LOCATION_MZONE)
			e3:SetCode(EFFECT_IMMUNE_EFFECT)
			-- 为e3设置客户端提示标志（真实缺陷[YGO323]：此处重复调用SetProperty直接覆盖了第68行设置的EFFECT_FLAG_SINGLE_RANGE，丢失单卡范围限制；应合并为e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CLIENT_HINT)）
			e3:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			e3:SetValue(s.efilter)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
		end
	elseif d==3 or d==6 then
		-- ●3·6：攻击力上升1000，
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetCode(EFFECT_UPDATE_ATTACK)
		e4:SetValue(1000)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e4)
		if not tc:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			-- 同1次的战斗阶段中最多2次可以向怪兽攻击。
			local e5=Effect.CreateEffect(c)
			e5:SetDescription(aux.Stringid(id,6))  --"「先手必掌」3·6效果适用中"
			e5:SetType(EFFECT_TYPE_SINGLE)
			e5:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
			e5:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			e5:SetValue(1)
			e5:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e5)
		end
	end
end
-- e1的价值函数：当破坏原因为战斗或效果破坏时返回1次代破次数，否则返回0
function s.indct(e,re,r,rp)
	if bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0 then
		return 1
	else return 0 end
end
-- e3的免疫过滤函数：免疫除「先手必掌」自身以外、由卡发动的魔法·陷阱卡的效果
function s.efilter(e,te)
	return te:GetOwner()~=e:GetOwner() and te:IsActivated()
		and not te:GetHandler():IsCode(id)
		and te:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
