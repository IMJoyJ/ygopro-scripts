--ウィッチクラフト・スクロール
-- 效果：
-- 这个卡名的②③的效果1回合只能有1次使用其中任意1个。
-- ①：1回合1次，自己的魔法师族怪兽战斗破坏怪兽时才能发动。自己从卡组抽1张。
-- ②：自己场上的「魔女术」怪兽为让效果发动而把手卡丢弃的场合，可以作为代替把这张卡送去墓地。
-- ③：这张卡在墓地存在，自己场上有「魔女术」怪兽存在的场合，自己结束阶段才能发动。这张卡在自己的魔法与陷阱区域表侧表示放置。
function c19673561.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ①：1回合1次，自己的魔法师族怪兽战斗破坏怪兽时才能发动。自己从卡组抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(19673561,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DESTROYING)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c19673561.drcon)
	e1:SetTarget(c19673561.drtg)
	e1:SetOperation(c19673561.drop)
	c:RegisterEffect(e1)
	-- ③：这张卡在墓地存在，自己场上有「魔女术」怪兽存在的场合，自己结束阶段才能发动。这张卡在自己的魔法与陷阱区域表侧表示放置。
	local e2=Effect.CreateEffect(c)
	-- 【真实脚本缺陷 - YGO261】非克隆效果 e2（③效果：从墓地返回魔陷区）误共用了 e1（①效果：抽卡）的 aux.Stringid(19673561,0)（"抽卡"），且 CDB 存在未引用的文本槽 idx=1（str2='返回场上'），明显是复制效果时忘记递增 Stringid 索引，导致游戏内提示文本错误。应改为 aux.Stringid(19673561,1)。
	e2:SetDescription(aux.Stringid(19673561,0))  --"抽卡"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,19673561)
	e2:SetCondition(c19673561.setcon)
	e2:SetTarget(c19673561.settg)
	e2:SetOperation(c19673561.setop)
	c:RegisterEffect(e2)
	-- ②：自己场上的「魔女术」怪兽为让效果发动而把手卡丢弃的场合，可以作为代替把这张卡送去墓地（通过自定义效果码 83289866 实现，并与③效果共用卡名1回合1次限制）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(83289866)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,19673561)
	c:RegisterEffect(e3)
end
-- 检查①效果发动条件：战破对方怪兽且在场、表侧表示、属于己方的魔法师族怪兽
function c19673561.drcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=eg:GetFirst()
	return rc:IsRelateToBattle() and rc:IsStatus(STATUS_OPPO_BATTLE)
		and rc:IsFaceup() and rc:IsRace(RACE_SPELLCASTER) and rc:IsControler(tp)
end
-- 检查①效果发动目标：判断己方是否能抽1张卡，并设置目标玩家、参数与操作信息
function c19673561.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测己方玩家是否可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设为己方 tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设为抽卡数 1
	Duel.SetTargetParam(1)
	-- 登记操作信息：玩家 tp 抽1张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 执行①效果处理：让目标玩家抽出指定数量的卡
function c19673561.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁信息获取目标玩家 p 与抽卡数量 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果抽 d 张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 过滤函数：判定是否为自己场上表侧表示的「魔女术」(0x128) 怪兽
function c19673561.rccfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x128)
end
-- 检查③效果发动条件：当前是自己回合且自己场上有「魔女术」怪兽
function c19673561.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前是否为己方回合（回合玩家等于 tp）
	return Duel.GetTurnPlayer()==tp
		-- 检测自己怪兽区是否存在表侧表示的「魔女术」怪兽
		and Duel.IsExistingMatchingCard(c19673561.rccfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 检查③效果发动目标：己方魔陷区有空位并登记离开墓地的操作信息
function c19673561.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判定己方魔法与陷阱区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
	-- 登记操作信息：这张卡将离开墓地（CATEGORY_LEAVE_GRAVE）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- 执行③效果处理：将墓地中的这张卡表侧表示放置到己方魔陷区
function c19673561.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时己方魔法与陷阱区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡从墓地以表侧表示移动到己方魔法与陷阱区域
		Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end
