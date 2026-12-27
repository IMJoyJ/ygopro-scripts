--ZS－幻影賢者
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：自己场上有「希望皇 霍普」怪兽存在的场合才能发动。自己从卡组抽1张。
-- ②：自己场上的怪兽在战斗阶段中被除外的场合，以那之内的1只为对象，把这张卡从场上除外才能发动。作为对象的怪兽在自己场上特殊召唤，对方场上有攻击力3000以下的怪兽存在的场合，选那之内的1只除外。
function c51865604.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：自己场上有「希望皇 霍普」怪兽存在的场合才能发动。自己从卡组抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51865604,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,51865604)
	e1:SetCondition(c51865604.condition)
	e1:SetTarget(c51865604.target)
	e1:SetOperation(c51865604.operation)
	c:RegisterEffect(e1)
	-- ②：自己场上的怪兽在战斗阶段中被除外的场合，以那之内的1只为对象，把这张卡从场上除外才能发动。作为对象的怪兽在自己场上特殊召唤，对方场上有攻击力3000以下的怪兽存在的场合，选那之内的1只除外。【真实缺陷/YGO402】e2 的 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE，且 sptg 亦未设置 CATEGORY_REMOVE 的 SetOperationInfo；与卡文、官方 FAQ 及 spop 第75行调用 Duel.Remove 不一致。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(51865604,1))  --"特殊召唤并除外"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_REMOVE)
	e2:SetCountLimit(1,51865604)
	e2:SetCondition(c51865604.spcon)
	e2:SetCost(c51865604.spcost)
	e2:SetTarget(c51865604.sptg)
	e2:SetOperation(c51865604.spop)
	c:RegisterEffect(e2)
end
-- 过滤①效果要求的条件怪兽：须为自己场上表侧表示的「希望皇 霍普」（0x107f）怪兽
function c51865604.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x107f)
end
-- ①效果的发动条件：检查自己怪兽区是否存在表侧表示的「希望皇 霍普」怪兽
function c51865604.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 在自己场上检查是否存在满足 cfilter 条件的表侧表示「希望皇 霍普」怪兽
	return Duel.IsExistingMatchingCard(c51865604.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的发动检查与目标信息设置：确认自己可以抽1张卡，设置对象玩家与抽卡数量参数
function c51865604.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查（chk==0）：确认发动玩家是否可以因效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为发动玩家 tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为抽卡数量 1
	Duel.SetTargetParam(1)
	-- 设置操作信息：声明本效果将让玩家 tp 抽1张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理函数：读取连锁对象玩家与参数并执行抽1张卡
function c51865604.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时设置的连锁对象玩家 p 与抽卡数量 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因（REASON_EFFECT）抽 d 张卡（1张）
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 过滤②效果可作为对象的被除外怪兽：须为表侧表示、上一位置为怪兽区、上一控制者为自己，且能被本效果特殊召唤并成为对象
function c51865604.spfilter(c,e,tp)
	return c:IsFaceup() and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsCanBeEffectTarget(e)
end
-- ②效果的发动条件：当前处于战斗阶段（PHASE_BATTLE_START 至 PHASE_BATTLE 之间），且被除外的卡片组 eg 中存在至少1只符合 spfilter 条件的怪兽
function c51865604.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前阶段是否为战斗阶段，并检查事件组 eg 中是否有自己场上刚被除外的可特召怪兽
	return (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE) and eg:IsExists(c51865604.spfilter,1,nil,e,tp)
end
-- ②效果的发动代价：检查并将场上的这张卡自身以表侧表示除外作为代价
function c51865604.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	-- 以代价原因（REASON_COST）将这张卡自身从场上表侧表示除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- 过滤对方场上可被除外的怪兽：须攻击力在3000以下且可以被除外
function c51865604.rmfilter(c)
	return c:IsAttackBelow(3000) and c:IsAbleToRemove()
end
-- ②效果的发动检查与目标选择函数：确认自己怪兽区有空格，并（按本脚本写法）检查对方场上是否有攻击力3000以下且可除外的怪兽，随后从事件组 eg 中选1只作为特召对象
function c51865604.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return eg:IsContains(chkc) and c51865604.spfilter(chkc,e,tp) end
	-- 发动合法性检查（chk==0）：确认自己主要怪兽区有至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查对方怪兽区是否存在至少1只攻击力3000以下且可除外的怪兽（注：脚本将其作为发动必要条件并会在 spop 中尝试除外）
		and Duel.IsExistingMatchingCard(c51865604.rmfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送提示信息“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local g=eg:FilterSelect(tp,c51865604.spfilter,1,1,nil,e,tp)
	-- 将选中的被除外怪兽 g 设定为当前连锁的对象卡片组
	Duel.SetTargetCard(g)
	-- 设置操作信息：声明本效果将把目标怪兽 g 特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数：将仍与效果有联系的目标怪兽特殊召唤到自己场上；若特召成功，则让玩家选对方场上1只攻击力3000以下的怪兽除外
function c51865604.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选定的被除外怪兽对象 tc
	local tc=Duel.GetFirstTarget()
	-- 检查目标怪兽是否仍与效果有联系，并将其以表侧表示特殊召唤到自己场上，判断是否特召成功
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 向发动玩家发送提示信息“请选择要除外的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让发动玩家从对方怪兽区选择1只满足 rmfilter 条件的怪兽 g（不取对象）
		local g=Duel.SelectMatchingCard(tp,c51865604.rmfilter,tp,0,LOCATION_MZONE,1,1,nil)
		-- 将选中的对方怪兽 g 以表侧表示效果除外。【真实缺陷/YGO402】发动型效果 e2 的 Operation 调用了 Duel.Remove，但 e2:SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，未包含 CATEGORY_REMOVE（sptg 亦漏写对应的 SetOperationInfo）。官方 FAQ 确认特召与除外对方怪兽为同时处理，应补充 CATEGORY_REMOVE。
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end
