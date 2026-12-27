--剣闘獣ゲオルディアス
-- 效果：
-- 「剑斗兽 斯巴达克斯」＋名字带有「剑斗兽」的怪兽
-- 把自己场上存在的上记的卡回到卡组的场合才能从融合卡组特殊召唤（不需要「融合」魔法卡）。这张卡战斗破坏怪兽送去墓地时，给与对方基本分破坏怪兽的守备力数值的伤害。这张卡进行战斗的战斗阶段结束时可以让这张卡回到融合卡组，从卡组把「剑斗兽 斯巴达克斯」以外的2只名字带有「剑斗兽」的怪兽在自己场上特殊召唤。
-- 【静态诊断核查：误报】YGO259 提示未检测到「融合」字段代码（0x46），实际卡文提及「融合」仅因描述「（不需要『融合』魔法卡）」及旧术语「融合卡组」；本卡采用接触融合手续（AddContactFusionProcedure）与特殊召唤限制（splimit），无需检查 0x46 字段
function c90957527.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合素材要求：「剑斗兽 斯巴达克斯」（79580323）＋1 只名字带有「剑斗兽」（0x1019）的怪兽
	aux.AddFusionProcCodeFun(c,79580323,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1019),1,true,true)
	-- 注册接触融合手续：将自己场上符合 cfilter 的融合素材送回卡组即可从额外卡组特殊召唤（无需「融合」魔法卡）
	aux.AddContactFusionProcedure(c,c90957527.cfilter,LOCATION_ONFIELD,0,aux.ContactFusionSendToDeck(c))
	-- 把自己场上存在的上记的卡回到卡组的场合才能从融合卡组特殊召唤（不需要「融合」魔法卡）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c90957527.splimit)
	c:RegisterEffect(e1)
	-- 这张卡战斗破坏怪兽送去墓地时，给与对方基本分破坏怪兽的守备力数值的伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(90957527,0))  --"伤害"
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetCondition(c90957527.damcon)
	e3:SetTarget(c90957527.damtg)
	e3:SetOperation(c90957527.damop)
	c:RegisterEffect(e3)
	-- 这张卡进行战斗的战斗阶段结束时可以让这张卡回到融合卡组，从卡组把「剑斗兽 斯巴达克斯」以外的2只名字带有「剑斗兽」的怪兽在自己场上特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(90957527,1))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c90957527.spcon)
	e4:SetCost(c90957527.spcost)
	e4:SetTarget(c90957527.sptg)
	e4:SetOperation(c90957527.spop)
	c:RegisterEffect(e4)
end
-- 特殊召唤限制函数：只要这张卡处于额外卡组（LOCATION_EXTRA），禁止通过常规效果特殊召唤（仅能通过接触融合手续出场）
function c90957527.splimit(e,se,sp,st)
	return e:GetHandler():GetLocation()~=LOCATION_EXTRA
end
-- 接触融合素材过滤函数：判定为「剑斗兽 斯巴达克斯」或名字带有「剑斗兽」的怪兽，且可作为代价送回卡组/额外卡组
function c90957527.cfilter(c)
	return (c:IsFusionCode(79580323) or c:IsFusionSetCard(0x1019) and c:IsType(TYPE_MONSTER))
		and c:IsAbleToDeckOrExtraAsCost()
end
-- 伤害效果发动条件函数：确认自身仍与战斗相关，且被战斗破坏的对方怪兽已送去墓地，同时将其守备力存入 e:SetLabel
function c90957527.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取本次战斗的攻击对象怪兽
	local d=Duel.GetAttackTarget()
	if c==a then
		e:SetLabel(d:GetDefense())
		return c:IsRelateToBattle() and d:IsLocation(LOCATION_GRAVE) and d:IsType(TYPE_MONSTER)
	else
		e:SetLabel(a:GetDefense())
		return c:IsRelateToBattle() and a:IsLocation(LOCATION_GRAVE) and a:IsType(TYPE_MONSTER)
	end
end
-- 伤害效果发动目标设置函数：设定伤害对象玩家为对方（1-tp）、参数为被破坏怪兽的守备力，并声明效果伤害信息
function c90957527.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local d=e:GetLabel()
	-- 将当前连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为被破坏怪兽的守备力 d
	Duel.SetTargetParam(d)
	-- 声明当前连锁的操作信息：将对对方造成 d 点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,d)
end
-- 伤害效果处理函数：从连锁信息读取目标玩家与伤害数值并造成效果伤害
function c90957527.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 读取当前连锁记录的目标玩家 p 与对象参数 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因（REASON_EFFECT）给予目标玩家 p 等同于 d 的伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 战斗阶段结束特招效果发动条件：检查这张卡本回合是否进行过战斗（GetBattledGroupCount()>0）
function c90957527.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetBattledGroupCount()>0
end
-- 战斗阶段结束特招效果发动代价：检查自身是否可作为代价返回额外卡组，并将其送回额外卡组
function c90957527.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToExtraAsCost() end
	-- 作为发动代价（REASON_COST）将自身返回额外卡组
	Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_COST)
end
-- 过滤从卡组特殊召唤的对象：除「剑斗兽 斯巴达克斯」（79580323）以外的名字带有「剑斗兽」（0x1019）且可正常特招的怪兽
function c90957527.filter(c,e,tp)
	return not c:IsCode(79580323) and c:IsSetCard(0x1019) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 战斗阶段结束特招效果发动检查：计算自身返回额外后可用怪兽格数，确认超过 1 格、未受「青眼精灵龙」限制且卡组存在至少 2 只合法怪兽
function c90957527.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己怪兽区当前的可用格数
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if e:GetHandler():GetSequence()<5 then ft=ft+1 end
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		return ft>1 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
			-- 检查卡组中至少存在 2 只符合 filter 条件的「剑斗兽」怪兽
			and Duel.IsExistingMatchingCard(c90957527.filter,tp,LOCATION_DECK,0,2,nil,e,tp)
	end
	-- 声明当前连锁的操作信息：将从卡组特殊召唤 2 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK)
end
-- 战斗阶段结束特招效果处理函数：复查「青眼精灵龙」限制和怪兽区空位后，从卡组选 2 只「剑斗兽」怪兽分步特殊召唤并注册其固有标记
function c90957527.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 处理时若怪兽区可用格数不足 2 格，则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	-- 获取卡组中所有符合 filter 条件的「剑斗兽」怪兽卡片组
	local g=Duel.GetMatchingGroup(c90957527.filter,tp,LOCATION_DECK,0,nil,e,tp)
	if g:GetCount()>=2 then
		-- 发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,2,2,nil)
		local tc=sg:GetFirst()
		-- 分解特殊召唤第 1 只选中的「剑斗兽」怪兽（表侧表示）
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		tc:RegisterFlagEffect(tc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD+RESET_DISABLE,0,0)
		tc=sg:GetNext()
		-- 分解特殊召唤第 2 只选中的「剑斗兽」怪兽（表侧表示）
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		tc:RegisterFlagEffect(tc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD+RESET_DISABLE,0,0)
		-- 统一完成分解特殊召唤流程并触发相关时点
		Duel.SpecialSummonComplete()
	end
end
