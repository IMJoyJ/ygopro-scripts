--剣闘獣トラケス
-- 效果：
-- 这张卡用名字带有「剑斗兽」的怪兽的效果特殊召唤成功的场合，这张卡进行战斗的战斗阶段结束时可以让这张卡回到卡组并抽1张卡。
function c65984457.initial_effect(c)
	-- 这张卡用名字带有「剑斗兽」的怪兽的效果特殊召唤成功的场合，这张卡进行战斗的战斗阶段结束时可以让这张卡回到卡组并抽1张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(65984457,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c65984457.spcon)
	e1:SetCost(c65984457.spcost)
	e1:SetTarget(c65984457.sptg)
	e1:SetOperation(c65984457.spop)
	c:RegisterEffect(e1)
end
-- 定义效果发动条件函数：自身是用「剑斗兽」怪兽效果特殊召唤的，且本回合进行过战斗
function c65984457.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自身是否满足剑斗兽共通特招条件（aux.gbspcon）且本回合战斗过的对象数大于0
	return aux.gbspcon(e,tp,eg,ep,ev,re,r,rp) and e:GetHandler():GetBattledGroupCount()>0
end
-- 定义效果发动代价函数：检查自身能否作为代价回卡组，并将自身洗回持有者卡组
function c65984457.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToDeckAsCost() end
	-- 将这张卡作为发动代价返回持有者卡组并洗牌
	Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
-- 定义效果发动检测函数：设定抽卡玩家、抽卡数量与抽卡操作信息（注意chk==0直接return true，缺少不能抽卡的校验）
function c65984457.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁的目标玩家为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 设置连锁的抽卡数量参数为1
	Duel.SetTargetParam(1)
	-- 【真实脚本缺陷/YGO360】本效果为选发诱发效果且顶层无条件声明了CATEGORY_DRAW并在Operation中执行Duel.Draw，但sptg的chk==0分支直接return true，完全未检查Duel.IsPlayerCanDraw。在受到「锁鸟」「圣殿的守护者」等禁止抽卡效果影响时会导致非法空发（白白回卡组作为代价却抽不到卡）。注：因自身回卡组是代价，若仅因卡组为0时回卡组会补足1张牌，修正时需区分禁止抽卡限制与卡组数量判断
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义效果处理函数：读取目标玩家与抽卡数量并执行抽卡
function c65984457.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁记录的目标玩家p与参数d（抽卡数量）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让目标玩家p以效果原因抽取d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
