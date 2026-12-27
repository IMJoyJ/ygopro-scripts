--幻蝋館の使者
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：对方怪兽的攻击宣言时才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
-- ③：对方战斗阶段结束时才能发动。对方场上的全部攻击表示怪兽直到下次的对方战斗阶段开始时不能把表示形式变更，不能作为融合·同调·超量·连接召唤的素材，效果无效化。
local s,id,o=GetID()
-- 注册卡片的三个效果：e1 为对方攻击宣言时从手卡特招的诱发选发效果（①），e2 为战斗双方不被战破的永续效果（②），e3 为对方战斗阶段结束时封锁并无效对方攻击表示怪兽的诱发选发效果（③）
function s.initial_effect(c)
	-- ①：对方怪兽的攻击宣言时才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡和怪兽进行战斗的场合，那2只不会被那次战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.indtg)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：对方战斗阶段结束时才能发动。对方场上的全部攻击表示怪兽直到下次的对方战斗阶段开始时不能把表示形式变更，不能作为融合·同调·超量·连接召唤的素材，效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.discon)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件 spcon：检查发起攻击宣言的怪兽控制者是否为对方
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 返回当前攻击怪兽的控制者是否为对方（1-tp）
	return Duel.GetAttacker():IsControler(1-tp)
end
-- 定义①效果的发动检测函数 sptg：确认自己怪兽区有空位且这张卡能够以当前效果正常特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在可用空格（大于 0）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 声明本次连锁的操作信息为将自身（e:GetHandler()）特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数 spop：若这张卡仍与当前效果保持联系，则将其特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
	-- 将这张卡以表侧表示（POS_FACEUP）特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的影响范围过滤函数 indtg：仅对这张卡自身以及正在与这张卡战斗的对方/另一只怪兽生效
function s.indtg(e,c)
	local tc=e:GetHandler()
	return c==tc or c==tc:GetBattleTarget()
end
-- 定义③效果的发动条件 discon：检查当前回合玩家是否为对方（1-tp）
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 返回当前回合玩家是否为对方（1-tp）
	return Duel.GetTurnPlayer()==1-tp
end
-- 定义卡片筛选函数 filter：检查怪兽是否处于攻击表示（POS_ATTACK）
function s.filter(c)
	return c:IsPosition(POS_ATTACK)
end
-- 定义③效果的发动检测函数 distg：确认对方怪兽区存在至少1只攻击表示怪兽
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区是否存在至少1只满足 s.filter（攻击表示）的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,0,LOCATION_MZONE,1,nil) end
end
-- 定义③效果的处理函数 disop：遍历对方场上全部攻击表示怪兽，附加直到下次对方战斗阶段开始前的表示形式变更封锁与素材封锁，并对其中可被无效的怪兽施加效果无效化
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方怪兽区所有攻击表示怪兽组成的卡片组 g
	local g=Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_MZONE,nil)
	if #g>0 then
		local tc=g:GetFirst()
		while tc do
			-- 直到下次的对方战斗阶段开始时不能把表示形式变更
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
			e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
			e1:SetRange(LOCATION_MZONE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE_START+RESET_OPPO_TURN)
			-- [脚本缺陷 YGO332] e1 为注册在单张怪兽 tc 上的单卡效果（EFFECT_TYPE_SINGLE + EFFECT_FLAG_SINGLE_RANGE + EFFECT_CANNOT_CHANGE_POSITION），ocgcore 引擎对单卡效果不读取 TargetRange（除非搭配 EFFECT_FLAG_SPSUM_PARAM 或特定召唤规则），此处 SetTargetRange(0,LOCATION_MZONE) 属冗余无效代码（多半系误混用 EFFECT_TYPE_FIELD 写法所致），应予删除。实际不影响运行结果。
			e1:SetTargetRange(0,LOCATION_MZONE)
			tc:RegisterEffect(e1)
			-- 直到下次的对方战斗阶段开始时不能作为融合·同调·超量·连接召唤的素材（后续 e3/e4/e5 克隆此效果并分别设置为融合/超量/连接素材限制）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
			e2:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
			e2:SetRange(LOCATION_MZONE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE_START+RESET_OPPO_TURN)
			e2:SetValue(1)
			tc:RegisterEffect(e2)
			local e3=e2:Clone()
			e3:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
			e3:SetValue(s.fuslimit)
			tc:RegisterEffect(e3)
			local e4=e2:Clone()
			e4:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
			tc:RegisterEffect(e4)
			local e5=e2:Clone()
			e5:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
			tc:RegisterEffect(e5)
			tc=g:GetNext()
		end
		-- 从卡片组 g 中筛选出可以被无效化的表侧表示效果怪兽组成卡片组 sg
		local sg=g:Filter(aux.NegateEffectMonsterFilter,nil)
		local sc=sg:GetFirst()
		while sc do
			-- 使与卡片 sc 有关的当前连锁效果全部无效化（直到变为里侧表示时重置）
			Duel.NegateRelatedChain(sc,RESET_TURN_SET)
			-- 赋予目标怪兽“效果无效化”（EFFECT_DISABLE），持续至离场/变里侧或下次对方战斗阶段开始时
			local e6=Effect.CreateEffect(c)
			e6:SetType(EFFECT_TYPE_SINGLE)
			e6:SetCode(EFFECT_DISABLE)
			e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e6:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE_START+RESET_OPPO_TURN)
			sc:RegisterEffect(e6)
			-- 赋予目标怪兽“发动并处理的效果无效化”（EFFECT_DISABLE_EFFECT），持续至离场/变里侧或下次对方战斗阶段开始时
			local e7=Effect.CreateEffect(c)
			e7:SetType(EFFECT_TYPE_SINGLE)
			e7:SetCode(EFFECT_DISABLE_EFFECT)
			e7:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e7:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE_START+RESET_OPPO_TURN)
			e7:SetValue(RESET_TURN_SET)
			sc:RegisterEffect(e7)
			sc=sg:GetNext()
		end
	end
end
-- 定义融合素材限制函数 fuslimit：仅当召唤类型为融合召唤（SUMMON_TYPE_FUSION）时禁止作为素材
function s.fuslimit(e,c,sumtype)
	return sumtype==SUMMON_TYPE_FUSION
end
