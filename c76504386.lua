--No.39 光の使者 希望皇ホープ
-- 效果：
-- 4星怪兽×2
-- ①：这张卡不会被和「No.」怪兽以外的怪兽的战斗破坏。
-- ②：自己·对方回合，把这张卡1个超量素材取除，以自己场上1只怪兽为对象才能发动。那只怪兽在这个回合只有1次不会被战斗·效果破坏。
-- ③：这个回合的第2次的攻击宣言时才能发动。这张卡攻击力上升2500，得到以下效果。
-- ●这张卡战斗破坏怪兽送去墓地时才能发动。那只怪兽在自己场上特殊召唤。
local s,id,o=GetID()
-- 初始化卡片：设置4星怪兽×2的超量召唤手续与苏生限制，注册①战斗破坏抗性、②取除素材赋予破坏抗性、③第2次攻击宣言时加攻并赋予苏生效果，并注册全局攻击宣言计数效果
function s.initial_effect(c)
	-- 为这张卡添加超量召唤手续：4星怪兽×2
	aux.AddXyzProcedure(c,nil,4,2)
	c:EnableReviveLimit()
	-- ①：这张卡不会被和「No.」怪兽以外的怪兽的战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.indes)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合，把这张卡1个超量素材取除，以自己场上1只怪兽为对象才能发动。那只怪兽在这个回合只有1次不会被战斗·效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"破坏抗性"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCost(s.indcost)
	e2:SetTarget(s.indtg)
	e2:SetOperation(s.indop)
	c:RegisterEffect(e2)
	-- ③：这个回合的第2次的攻击宣言时才能发动。这张卡攻击力上升2500，得到以下效果。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"攻击力上升"
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.atkcon)
	e3:SetTarget(s.atktg)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
	if not s.global_check then
		s.global_check=true
		-- ●这张卡战斗破坏怪兽送去墓地时才能发动。那只怪兽在自己场上特殊召唤。（同时注册全局攻击宣言事件监听ge1以统计本回合攻击宣言次数）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_ATTACK_ANNOUNCE)
		ge1:SetOperation(s.checkop)
		-- 全局注册攻击宣言监听效果ge1，用于统计当回合已发生的攻击宣言次数
		Duel.RegisterEffect(ge1,0)
	end
end
-- 在辅助表aux.xyz_number中登记本卡的「No.」编号为39
aux.xyz_number[76504386]=39
-- 全局攻击宣言处理函数：每次攻击宣言时为双方玩家登记回合结束重置的标识效果
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 为玩家tp注册1个持续到回合结束的标识效果（id），记录本回合攻击宣言次数
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
	-- 为对方玩家1-tp注册1个持续到回合结束的标识效果（id），记录本回合攻击宣言次数
	Duel.RegisterFlagEffect(1-tp,id,RESET_PHASE+PHASE_END,0,1)
end
-- 战斗破坏抗性判定函数：与卡名不含「No.」（0x48）的怪兽战斗时不会被破坏
function s.indes(e,c)
	return not c:IsSetCard(0x48)
end
-- ②效果代价函数：检查并取除这张卡的1个超量素材
function s.indcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果对象函数：检查并选择自己场上1只怪兽作为对象（注：第62行chkc校验存在缺失位置限定缺陷）
function s.indtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验仅判断chkc:IsControler(tp) and chkc:IsType(TYPE_MONSTER)，缺少位置限定chkc:IsLocation(LOCATION_MZONE)，与下方IsExistingTarget/SelectTarget限定的自己怪兽区（aux.TRUE）不一致；暗迁士等转移对象效果可能将对象非法转移至墓地/手卡/除外区/魔陷区中控制者为tp的怪兽卡上，违背卡文「自己场上1只怪兽」，应改为return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp)
	if chkc then return chkc:IsControler(tp) and chkc:IsType(TYPE_MONSTER) end
	-- 发动前检查（chk==0）自己场上（LOCATION_MZONE）是否存在至少1只可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_MZONE,0,1,nil) end
	-- 向玩家tp发送提示消息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家tp选择自己场上1只怪兽作为对象
	Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果处理函数：给目标怪兽赋予本回合只有1次不会被战斗·效果破坏的永续效果
function s.indop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		-- 那只怪兽在这个回合只有1次不会被战斗·效果破坏。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_SET_AVAILABLE)
		e1:SetCountLimit(1)
		e1:SetValue(s.valcon)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 破坏抗性判定值函数：破坏原因包含战斗破坏（REASON_BATTLE）或效果破坏（REASON_EFFECT）时返回true
function s.valcon(e,re,r,rp)
	return bit.band(r,REASON_BATTLE+REASON_EFFECT)~=0
end
-- ③效果发动条件函数：判断当前是否为本回合的第2次攻击宣言
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检测本回合已记录的攻击宣言标识数是否等于1（即当前正处于第2次攻击宣言）
	return Duel.GetFlagEffect(tp,id)==1
end
-- ③效果目标函数：发动前检查固定返回true
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- ③效果处理函数：提升这张卡2500攻击力，若未受到攻击力变动反转影响则赋予战斗破坏送墓时苏生对方怪兽的效果
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToChain() then
		-- 这张卡攻击力上升2500
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(2500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
		if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			-- 得到以下效果。●这张卡战斗破坏怪兽送去墓地时才能发动。那只怪兽在自己场上特殊召唤。
			local e2=Effect.CreateEffect(c)
			e2:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
			e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
			e2:SetCode(EVENT_BATTLE_DESTROYING)
			e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
			-- 设置获得效果的发动条件为aux.bdgcon：自身与战斗有关且被战斗破坏的怪兽已送去墓地
			e2:SetCondition(aux.bdgcon)
			e2:SetTarget(s.sptg)
			e2:SetOperation(s.spop)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e2)
			c:RegisterFlagEffect(id+o,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))  --"已得到效果"
		end
	end
end
-- 获得效果的目标函数：检查并记录被战斗破坏的怪兽bc为处理对象并登记特殊召唤信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetHandler():GetBattleTarget()
	if chk==0 then
		-- 发动前检查（chk==0）自己主要怪兽区是否有至少1个空位
		return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and bc:IsLocation(LOCATION_GRAVE)
			and bc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
	end
	-- 将战斗破坏送去墓地的怪兽bc设置为当前连锁的对象（不取对象）
	Duel.SetTargetCard(bc)
	-- 登记当前连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON），目标为bc
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,bc,1,0,0)
end
-- 获得效果的处理函数：将目标怪兽特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡tc
	local tc=Duel.GetFirstTarget()
	-- 检查tc是否仍与当前连锁有联系，且满足王家长眠之谷相关过滤（不受墓地封锁影响）
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 将目标怪兽tc以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
