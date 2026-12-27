--虹の古代都市－レインボー・ルイン
-- 效果：
-- ①：得到自己的魔法与陷阱区域的「宝玉兽」卡数量的以下效果。
-- ●1张以上：这张卡不会被效果破坏。
-- ●2张以上：1回合1次，可以把对自己的战斗伤害变成一半。
-- ●3张以上：魔法·陷阱卡的发动时，把自己场上1只表侧表示的「宝玉兽」怪兽送去墓地才能发动。那个发动无效并破坏。
-- ●4张以上：1回合1次，可以发动。自己抽1张。
-- ●5张：1回合1次，以自己的魔法与陷阱区域1张「宝玉兽」卡为对象才能发动。那张卡特殊召唤。
function c34487429.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 对应效果原文：「①：得到自己的魔法与陷阱区域的「宝玉兽」卡数量的以下效果。●1张以上：这张卡不会被效果破坏。」
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCondition(c34487429.desrepcon)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 对应效果原文：「●3张以上：魔法·陷阱卡的发动时，把自己场上1只表侧表示的「宝玉兽」怪兽送去墓地才能发动。那个发动无效并破坏。」
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(34487429,1))  --"魔法·陷阱发动无效并破坏"
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	-- 【误报/YGO364】经查Konami官方FAQ（cid=7079），「虹之古代都市」的「●3张以上」魔法·陷阱发动无效效果明确裁定「ダメージステップには発動できません」（不能在伤害步骤发动）；因此脚本未添加 `EFFECT_FLAG_DAMAGE_STEP` 和 `EFFECT_FLAG_DAMAGE_CAL` 是符合官方裁定的正确写法。
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCondition(c34487429.discon)
	e3:SetCost(c34487429.discost)
	e3:SetTarget(c34487429.distg)
	e3:SetOperation(c34487429.disop)
	c:RegisterEffect(e3)
	-- 对应效果原文：「●4张以上：1回合1次，可以发动。自己抽1张。」
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(34487429,2))  --"从自己卡组抽1张卡"
	e4:SetCategory(CATEGORY_DRAW)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c34487429.drcon)
	e4:SetTarget(c34487429.drtg)
	e4:SetOperation(c34487429.drop)
	c:RegisterEffect(e4)
	-- 对应效果原文：「●5张：1回合1次，以自己的魔法与陷阱区域1张「宝玉兽」卡为对象才能发动。那张卡特殊召唤。」
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(34487429,3))  --"魔法与陷阱卡区域的「宝玉兽」卡特殊召唤"
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_FZONE)
	e5:SetCountLimit(1)
	e5:SetCondition(c34487429.spcon)
	e5:SetTarget(c34487429.sptg)
	e5:SetOperation(c34487429.spop)
	c:RegisterEffect(e5)
	-- 对应效果原文：「●2张以上：1回合1次，可以把对自己的战斗伤害变成一半。」
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(34487429,0))  --"伤害减半"
	e6:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e6:SetRange(LOCATION_FZONE)
	e6:SetCode(EVENT_PRE_BATTLE_DAMAGE)
	e6:SetCondition(c34487429.rdcon)
	e6:SetOperation(c34487429.rdop)
	c:RegisterEffect(e6)
end
-- 筛选函数：表侧表示的「宝玉兽」（0x1034）卡
function c34487429.filter1(c)
	return c:IsFaceup() and c:IsSetCard(0x1034)
end
-- 1张以上效果的适用条件：自己魔法与陷阱区域存在表侧表示的「宝玉兽」卡
function c34487429.desrepcon(e)
	-- 检查控制者魔法与陷阱区域是否存在至少1张满足filter1的卡
	return Duel.IsExistingMatchingCard(c34487429.filter1,e:GetHandler():GetControler(),LOCATION_SZONE,0,1,nil)
end
-- 3张以上效果的发动条件：发动的是魔法·陷阱卡的发动、该连锁可被无效，且自己魔法与陷阱区域存在至少3张「宝玉兽」卡
function c34487429.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查触发连锁re是否属于魔法·陷阱卡的发动（EFFECT_TYPE_ACTIVATE）且该连锁可被无效
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
		-- 检查自己魔法与陷阱区域是否存在至少3张「宝玉兽」卡（注：此处未用filter1检查表侧，通常魔陷区的宝玉兽均为表侧）
		and Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_SZONE,0,3,nil,0x1034)
end
-- 代价筛选函数：表侧表示的「宝玉兽」卡且可作为代价送去墓地
function c34487429.filter2(c)
	return c:IsFaceup() and c:IsSetCard(0x1034) and c:IsAbleToGraveAsCost()
end
-- 3张以上效果的发动代价：把自己怪兽区1只表侧表示的「宝玉兽」怪兽送去墓地
function c34487429.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价可行性检查：确认自己怪兽区存在至少1只符合filter2的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c34487429.filter2,tp,LOCATION_MZONE,0,1,nil) end
	-- 发送选卡提示：「请选择要送去墓地的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己怪兽区选择1只满足filter2的「宝玉兽」怪兽
	local g=Duel.SelectMatchingCard(tp,c34487429.filter2,tp,LOCATION_MZONE,0,1,1,nil)
	-- 将所选怪兽以代价原因（REASON_COST）送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 3张以上效果的目标函数：登记无效该连锁的操作信息，若对方卡可破坏且仍与效果关联则一并登记破坏信息
function c34487429.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：无效eg的发动
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置连锁操作信息：破坏eg
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 3张以上效果的处理函数：使触发连锁的发动无效，若成功且原卡仍与该效果关联则将其破坏
function c34487429.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的发动无效，并确认原卡仍与效果re关联
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将eg以效果原因破坏
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 4张以上效果的发动条件：自己魔法与陷阱区域存在至少4张表侧表示的「宝玉兽」卡
function c34487429.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔法与陷阱区域是否存在至少4张满足filter1的卡
	return Duel.IsExistingMatchingCard(c34487429.filter1,tp,LOCATION_SZONE,0,4,nil)
end
-- 4张以上效果的目标函数：确认自己能抽1张卡，设置对象玩家与抽卡数并登记抽卡操作信息
function c34487429.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以通过效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将连锁的对象玩家设置为tp
	Duel.SetTargetPlayer(tp)
	-- 将连锁的对象参数（抽卡数量）设置为1
	Duel.SetTargetParam(1)
	-- 设置连锁操作信息：自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 4张以上效果的处理函数：读取对象玩家与抽卡数并执行抽卡
function c34487429.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁信息中获取对象玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 5张效果的发动条件：自己魔法与陷阱区域存在5张表侧表示的「宝玉兽」卡
function c34487429.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔法与陷阱区域是否存在至少5张满足filter1的卡
	return Duel.IsExistingMatchingCard(c34487429.filter1,tp,LOCATION_SZONE,0,5,nil)
end
-- 特殊召唤筛选函数：表侧表示的「宝玉兽」卡且可被效果特殊召唤
function c34487429.filter3(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x1034) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 5张效果的目标函数：校验转移对象并确认自己怪兽区有空位及魔陷区有可特召的「宝玉兽」卡
function c34487429.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c34487429.filter3(chkc,e,tp) end
	-- 检查自己主要怪兽区是否存在至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己魔法与陷阱区域是否存在至少1张满足filter3且可成为对象的卡
		and Duel.IsExistingTarget(c34487429.filter3,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 发送选卡提示：「请选择要特殊召唤的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己魔法与陷阱区域选择1张满足filter3的卡作为对象
	local g=Duel.SelectTarget(tp,c34487429.filter3,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：特殊召唤对象g
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 5张效果的处理函数：若对象仍与效果关联则将其表侧表示特殊召唤到自己场上
function c34487429.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中指定的唯一对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象tc表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 2张以上效果的适用条件：自己受到战斗伤害、本回合尚未使用过此减半效果（FlagEffect==0）且自己魔陷区有至少2张表侧「宝玉兽」卡
function c34487429.rdcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and e:GetHandler():GetFlagEffect(34487429)==0
		-- 检查自己魔法与陷阱区域是否存在至少2张满足filter1的卡
		and Duel.IsExistingMatchingCard(c34487429.filter1,tp,LOCATION_SZONE,0,2,nil)
end
-- 2张以上效果的处理函数：询问玩家是否将本次对自己的战斗伤害减半，确认后修改伤害并记录本回合已使用标记
function c34487429.rdop(e,tp,eg,ep,ev,re,r,rp)
	-- 询问玩家是否适用「虹之古代都市」的战斗伤害减半效果
	if Duel.SelectEffectYesNo(tp,e:GetHandler()) then
		-- 将玩家tp受到的本次战斗伤害改为原值的一半（向下取整）
		Duel.ChangeBattleDamage(tp,math.floor(ev/2))
		e:GetHandler():RegisterFlagEffect(34487429,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
