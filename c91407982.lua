--フォーチュン・ヴィジョン
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：作为这张卡的发动时的效果处理，可以从卡组把1张「命运女郎」卡加入手卡。
-- ②：1回合1次，自己场上的卡被效果除外的场合才能发动。这个回合，自己场上的怪兽不会被效果破坏。
-- ③：1回合1次，对方场上的卡被效果除外的场合才能发动。这个回合，自己受到的战斗伤害只有1次变成0。
function c91407982.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，可以从卡组把1张「命运女郎」卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,91407982+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(c91407982.activate)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己场上的卡被效果除外的场合才能发动。这个回合，自己场上的怪兽不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(91407982,1))  --"自己场上的怪兽不会被效果破坏"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c91407982.indcon)
	e2:SetOperation(c91407982.indop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(91407982,2))  --"自己受到的战斗伤害只有1次变成0"
	e3:SetCondition(c91407982.damcon)
	e3:SetOperation(c91407982.damop)
	-- 【YGO400 / 需核实】注册③效果e3（仅使本回合自己受到的战斗伤害1次变0）时未检测aux.bpcon或Duel.IsAbleToEnterBP()；官方FAQ(cid=14508)未明示③在先攻第1回合、无法进战阶回合或MP2/结束阶段禁止发动，故暂不能仅凭该FAQ断定漏写bpcon，但建议结合OCG通用空发裁定核实；另注意e3绑定的damop存在已由官方FAQ(fid=22593)证实的重置时机真实缺陷（详见damop注释）
	c:RegisterEffect(e3)
end
-- 定义检索过滤函数：须为「命运女郎」字段（0x31）且可加入手卡的卡片
function c91407982.filter(c)
	return c:IsSetCard(0x31) and c:IsAbleToHand()
end
-- 定义①卡发动时的效果处理函数：处理时可任选是否从卡组将1张「命运女郎」卡加入手卡
function c91407982.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从自己卡组获取全部满足c91407982.filter条件的「命运女郎」卡片组g
	local g=Duel.GetMatchingGroup(c91407982.filter,tp,LOCATION_DECK,0,nil)
	-- 若卡组存在可检索卡，询问玩家tp是否执行加入手卡处理
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(91407982,0)) then  --"是否从卡组把1张「命运女郎」卡加入手卡？"
		-- 向玩家tp发送选择提示信息：“请选择要加入手牌的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将所选「命运女郎」卡sg作为效果加入手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 向对方玩家1-tp展示刚刚加入手卡的卡片sg
		Duel.ConfirmCards(1-tp,sg)
	end
end
-- 定义②③共用的诱发过滤函数：卡片原本在场上、上一控制者为指定玩家tp且因效果离开（被效果除外）
function c91407982.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousControler(tp) and c:IsReason(REASON_EFFECT)
end
-- 定义②效果的发动条件函数：判断被除外的卡片组eg中是否存在自己场上的卡被效果除外
function c91407982.indcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c91407982.cfilter,1,nil,tp)
end
-- 定义②效果的处理函数：向玩家tp注册本回合自己场上怪兽不会被效果破坏的场地持续效果（包含之后新出场的怪兽）
function c91407982.indop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个回合，自己场上的怪兽不会被效果破坏。③：1回合1次，对方场上的卡被效果除外的场合才能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合赋予己方怪兽效果破坏抗性的场地效果e1注册给玩家tp
	Duel.RegisterEffect(e1,tp)
end
-- 定义③效果的发动条件函数：判断被除外的卡片组eg中是否存在对方场上的卡被效果除外
function c91407982.damcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c91407982.cfilter,1,nil,1-tp)
end
-- 【真实缺陷 / FAQ fid=22593】定义③效果的处理函数，注册使自己受到的战斗伤害变成0的场地效果；但SetReset(RESET_PHASE+PHASE_DAMAGE_CAL+PHASE_END)会在首次伤害计算结束时（ocgcore/processor.cpp:2926,3055）无条件重置，即使该次战斗自己未实际受到战斗伤害（如守备被破坏且无贯穿）也会错误消耗这次机会，违背官方裁定“顺延至下一次实际受战伤的战斗”，应改用仅在实际将大于0的战斗伤害变为0时才消耗重置的写法
function c91407982.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / FAQ fid=22593】这个回合，自己受到的战斗伤害只有1次变成0。（注：脚本采用RESET_PHASE+PHASE_DAMAGE_CAL+PHASE_END会在首次进入伤害计算结束即无条件重置，哪怕该次战斗未受战斗伤害也会被消耗，与官方裁定不符）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_DAMAGE_CAL+PHASE_END)
	-- 将使战斗伤害变为0的效果e1注册给玩家tp（受RESET_PHASE+PHASE_DAMAGE_CAL+PHASE_END缺陷影响，若首战未实际受战斗伤害也会提前重置失效）
	Duel.RegisterEffect(e1,tp)
end
