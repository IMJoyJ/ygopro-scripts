--レイズ・ムーンの天 シエロ－ノーモアベット
-- 效果：
-- 7星「盈彩月夜」怪兽×2
-- 这张卡不能作为融合·超量·连接召唤的素材。
-- ①：这张卡只要在额外怪兽区域存在，得到以下效果。
-- ●这张卡不受其他卡的效果影响。
-- ●包含从卡组把卡加入手卡效果的对方发动的效果的处理时，可以把那个效果变成「自己抽1张」。
-- ●自己·对方回合1次，把这张卡1个超量素材取除才能发动。自己抽1张。
-- ②：这张卡被对方送去墓地的场合才能发动。自己抽1张。
local s,id,o=GetID()
-- 初始化卡片效果：设置2只7星「盈彩月夜」怪兽的超量召唤手续与苏生限制，并依次注册不能作为素材(e1~e3)、免疫效果(e4)、改写对方检索/抽卡效果(e5)、取除素材抽1张(e6)及被对方送墓抽1张(e7)共7个效果
function s.initial_effect(c)
	-- 添加超量召唤手续：使用2只7星的「盈彩月夜」(0x1ec)怪兽进行超量召唤
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x1ec),7,2)
	c:EnableReviveLimit()
	-- 这张卡不能作为融合·超量·连接召唤的素材。（本段e1实现不能作为超量召唤的素材，随后e2、e3克隆实现融合与连接限制）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_BE_FUSION_MATERIAL)
	e2:SetValue(s.fuslimit)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	c:RegisterEffect(e3)
	-- ●这张卡不受其他卡的效果影响。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_IMMUNE_EFFECT)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(s.imcon)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- ●包含从卡组把卡加入手卡效果的对方发动的效果的处理时，可以把那个效果变成「自己抽1张」。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1))  --"是否改变效果？"
	-- 【轻微规范问题 YGO402（Info）】e5为不入连锁的EFFECT_TYPE_CONTINUOUS效果，SetCategory仅对入连锁效果有效（用于IsHasCategory检测等），此处e5:SetCategory(CATEGORY_DRAW)属冗余设置，不影响实际结算
	e5:SetCategory(CATEGORY_DRAW)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_CHAIN_SOLVING)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCondition(s.drcon)
	e5:SetOperation(s.drop)
	c:RegisterEffect(e5)
	-- ●自己·对方回合1次，把这张卡1个超量素材取除才能发动。自己抽1张。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,2))  --"抽卡效果"
	e6:SetCategory(CATEGORY_DRAW)
	e6:SetType(EFFECT_TYPE_QUICK_O)
	e6:SetCode(EVENT_FREE_CHAIN)
	e6:SetRange(LOCATION_MZONE)
	e6:SetHintTiming(TIMING_DRAW_PHASE,TIMING_DRAW_PHASE+TIMING_CHAIN_END)
	e6:SetCountLimit(1)
	e6:SetCondition(s.imcon)
	e6:SetCost(s.drcost2)
	e6:SetTarget(s.drtg2)
	e6:SetOperation(s.drop2)
	c:RegisterEffect(e6)
	-- ②：这张卡被对方送去墓地的场合才能发动。自己抽1张。
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(id,3))  --"抽卡效果"
	e7:SetCategory(CATEGORY_DRAW)
	e7:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e7:SetCode(EVENT_TO_GRAVE)
	e7:SetProperty(EFFECT_FLAG_DELAY)
	e7:SetCondition(s.drcon2)
	e7:SetTarget(s.drtg2)
	e7:SetOperation(s.drop2)
	c:RegisterEffect(e7)
end
-- 融合素材限制的Value函数：仅在召唤类型为融合召唤(SUMMON_TYPE_FUSION)时禁止作为融合素材
function s.fuslimit(e,c,sumtype)
	return sumtype==SUMMON_TYPE_FUSION
end
-- 额外怪兽区域判定函数：通过GetSequence()>4检查这张卡是否位于额外怪兽区域（序号5或6）
function s.imcon(e)
	return e:GetHandler():GetSequence()>4
end
-- e5效果的适用条件：对方发动包含抽卡(CATEGORY_DRAW)或检索(CATEGORY_SEARCH)的效果、对方当前能抽1张卡，且这张卡在额外怪兽区域存在
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	local ex4=re:IsHasCategory(CATEGORY_DRAW)
	local ex5=re:IsHasCategory(CATEGORY_SEARCH)
	-- 检查效果re是否含有CATEGORY_DRAW或CATEGORY_SEARCH分类、发动者是否为对方(1-tp)，以及对方是否能通过效果抽1张卡
	return (ex4 or ex5) and rp==1-tp and Duel.IsPlayerCanDraw(1-tp,1)
		and e:GetHandler():GetSequence()>4
end
-- e5效果的处理函数：询问控制者是否适用效果变更，若选择“是”则提示卡片动画、清空该连锁对象并把该连锁的效果处理函数替换为s.repop
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 弹出是否发动该变更效果的询问提示（提示文本为“是否改变效果？”）
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,1)) then  --"是否改变效果？"
		-- 播放这张卡的卡片提示动画(HINT_CARD)，表明是不入连锁的处理
		Duel.Hint(HINT_CARD,0,id)
		local g=Group.CreateGroup()
		-- 将对方连锁ev原本的对象卡片清空为新建的空卡片组g
		Duel.ChangeTargetCard(ev,g)
		-- 将对方连锁ev的实际效果处理函数改写为s.repop（变为“自己抽1张”）
		Duel.ChangeChainOperation(ev,s.repop)
	end
end
-- 被改写后的效果处理函数：由原效果发动者tp（即对方）抽1张卡
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 让原效果发动玩家tp以效果原因抽1张卡
	Duel.Draw(tp,1,REASON_EFFECT)
end
-- e6效果的发动代价：检查并取除这张卡的1个超量素材
function s.drcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- e6与e7共用的目标函数：检查自己是否能抽1张卡，并设置目标玩家为自己、参数为1及抽卡操作信息
function s.drtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp是否可以通过效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为抽卡数量1
	Duel.SetTargetParam(1)
	-- 设置当前连锁的操作信息：预计由玩家tp抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- e6与e7共用的处理函数：读取目标玩家与数量并执行抽卡
function s.drop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁设置的对象玩家p与抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- e7效果的发动条件：检查这张卡之前由自己控制(IsPreviousControler(tp))，且是因对方(rp==1-tp)送去墓地的
function s.drcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp)
end
