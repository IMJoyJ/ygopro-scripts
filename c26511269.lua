--罰ゲーム「GREED－欲望の幻像－」
local s,id,o=GetID()
-- 初始化卡片效果：注册卡片发动效果e1，并设置全局监听效果ge1以追踪抽卡阶段以外从卡组加入手卡的事件。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：对方在抽卡阶段以外从卡组抽卡或把卡加入手卡的回合才能发动。给与对方为对方手卡数量×400的伤害，对方手卡·场上·墓地的卡有20张以上的场合，可以再把对方手卡全部除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.damcon)
	e1:SetTarget(s.damtg)
	e1:SetOperation(s.damop)
	c:RegisterEffect(e1)
	if not s.global_check then
		s.global_check=true
		-- 判定对方在抽卡阶段以外是否从卡组抽卡或把卡加入过手卡；处理时给与对方为对方手卡数量×400的伤害，那之后对方手卡·场上·墓地的卡有20张以上的场合，可以把对方手卡全部表侧除外。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_HAND)
		ge1:SetOperation(s.checkop)
		-- 将全局持续监听效果ge1注册到游戏全局环境中，对双方生效。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局事件处理函数：检测抽卡阶段以外从卡组加入手卡的卡片，并为对应玩家登记持续至回合结束的标识。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 若当前处于抽卡阶段则直接返回，不记录标识。
	if Duel.GetCurrentPhase()==PHASE_DRAW then return end
	-- 遍历本次加入手卡事件涉及的所有卡片。
	for tc in aux.Next(eg) do
		if tc:IsPreviousLocation(LOCATION_DECK) then
			if tc:IsReason(REASON_DRAW) then
				-- 若因抽卡加入手卡，则为该卡的控制者登记本卡ID的全局标识（持续至结束阶段）。
				Duel.RegisterFlagEffect(tc:GetControler(),id,RESET_PHASE+PHASE_END,0,1)
			else
				-- 若非因抽卡从卡组加入手卡，则为引发该操作的玩家rp登记本卡ID的全局标识（持续至结束阶段）。
				Duel.RegisterFlagEffect(rp,id,RESET_PHASE+PHASE_END,0,1)
			end
		end
	end
end
-- 发动条件函数：检查对方本回合是否已登记抽卡阶段以外从卡组加入手卡的全局标识。
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断对方的本卡ID全局标识数量是否大于0。
	return Duel.GetFlagEffect(1-tp,id)>0
end
-- 发动目标检测与信息设置函数：确认对方至少有1张手卡，设定对象玩家为对方并登记伤害操作信息。
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计对方当前的手卡数量ct。
	local ct=Duel.GetMatchingGroupCount(aux.TRUE,tp,0,LOCATION_HAND,nil)
	if chk==0 then return ct>0 end
	-- 将当前连锁的对象玩家设置为对方（1-tp）。
	Duel.SetTargetPlayer(1-tp)
	-- 向引擎登记对对方造成（当前对方手卡数量×400）点效果伤害的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,ct*400)
end
-- 效果处理函数：对目标玩家造成其手卡数量×400的伤害，若造成伤害且对方手卡·场上·墓地合计有20张以上卡，可选择将对方手卡全部表侧除外。
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取设定的目标玩家p。
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 重新统计对方当前的手卡数量ct。
	local ct=Duel.GetMatchingGroupCount(aux.TRUE,tp,0,LOCATION_HAND,nil)
	-- 对玩家p造成ct×400点效果伤害，并判断实际造成的伤害是否不为0。
	if Duel.Damage(p,ct*400,REASON_EFFECT)~=0 then
		-- 获取对方手卡中所有可以被除外的卡片组g。
		local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_HAND,nil)
		-- 检查对方手卡·场上·墓地中合计是否存在至少20张卡。
		if Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,20,nil)
			and g:GetCount()>0
			-- 询问己方玩家tp是否要发动追加处理（将对方手卡全部除外）。
			and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
			-- 插入效果处理断点，使之前的伤害处理与之后的除外处理视为不同时处理。
			Duel.BreakEffect()
			-- 将对方手卡中的卡片组g以表侧表示效果除外。
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end
