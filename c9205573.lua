--Evil★Twin キスキル
-- 效果：
-- 包含「姬丝基勒」怪兽的怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合，若自己场上有「璃拉」怪兽存在则能发动。自己抽1张。
-- ②：自己·对方的主要阶段，自己场上没有「璃拉」怪兽存在的场合才能发动。从自己墓地把1只「璃拉」怪兽特殊召唤。这个回合，自己不是恶魔族怪兽不能从额外卡组特殊召唤。
function c9205573.initial_effect(c)
	-- 添加连接召唤手续：需要包含「姬丝基勒」怪兽在内的任意怪兽2只作为连接素材
	aux.AddLinkProcedure(c,nil,2,2,c9205573.lcheck)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡特殊召唤的场合，若自己场上有「璃拉」怪兽存在则能发动。自己抽1张。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9205573,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_ACTIVATE_CONDITION)
	e1:SetCountLimit(1,9205573)
	e1:SetCondition(c9205573.drcon)
	e1:SetTarget(c9205573.drtg)
	e1:SetOperation(c9205573.drop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己·对方的主要阶段，自己场上没有「璃拉」怪兽存在的场合才能发动。从自己墓地把1只「璃拉」怪兽特殊召唤。（缺陷：SetCountLimit 误写为 92055734，见第28行诊断）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9205573,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_MAIN_END)
	-- 【真实缺陷 YGO327】e2:SetCountLimit(1,92055734) 使用了与本卡卡号（9205573）无关的 8 位卡号 92055734，明显是笔误（规范做法是给第二效果加偏移，如 9205573+1 即 9205574），若 92055734 被其他卡占用会导致与其错误共享回合次数限制，应改为 9205574（或 9205573+1）。
	e2:SetCountLimit(1,92055734)
	e2:SetCondition(c9205573.spcon)
	e2:SetTarget(c9205573.sptg)
	e2:SetOperation(c9205573.spop)
	c:RegisterEffect(e2)
end
-- 连接素材整体校验：素材组 g 中至少包含1张卡名带有「姬丝基勒」（0x152）的怪兽
function c9205573.lcheck(g,lc)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x152)
end
-- 过滤条件：检查卡片是否是表侧表示的「璃拉」（0x153）怪兽
function c9205573.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x153)
end
-- ①效果发动条件：检查自己怪兽区是否存在表侧表示的「璃拉」怪兽
function c9205573.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否有至少1只满足 cfilter 的「璃拉」怪兽
	return Duel.IsExistingMatchingCard(c9205573.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果发动时处理：检查自己能否抽1张卡，设置对象玩家与抽卡数量并声明抽卡操作信息
function c9205573.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查（chk==0）：确认玩家 tp 可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为发动者 tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为 1
	Duel.SetTargetParam(1)
	-- 设置操作信息：玩家 tp 将抽 1 张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果处理：读取连锁的对象玩家与抽卡数量，执行效果抽卡
function c9205573.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家 p 和对象参数（抽卡数）d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因抽 d 张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
-- ②效果发动条件：必须在自己或对方的主要阶段1/2，且自己怪兽区没有表侧表示的「璃拉」怪兽
function c9205573.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否是主要阶段1或主要阶段2
	return (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
		-- 且自己怪兽区不存在表侧表示的「璃拉」怪兽
		and not Duel.IsExistingMatchingCard(c9205573.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 过滤条件：检查卡片是否是「璃拉」怪兽且可以被当前效果正常特殊召唤
function c9205573.spfilter(c,e,tp)
	return c:IsSetCard(0x153) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动时处理：检查自己怪兽区是否有空位且墓地有可苏生的「璃拉」怪兽，并声明特殊召唤操作信息
function c9205573.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查（chk==0）：确认自己主要怪兽区至少有 1 个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且自己墓地存在至少 1 只满足 spfilter 的「璃拉」怪兽
		and Duel.IsExistingMatchingCard(c9205573.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己墓地特殊召唤 1 只怪兽（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果处理：若有空位则从墓地选 1 只「璃拉」怪兽特殊召唤（防王家长眠之谷），并在之后施加本回合从额外卡组特召恶魔族以外怪兽的限制
function c9205573.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否仍有空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向玩家发送提示消息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 经王家长眠之谷过滤后，让玩家从自己墓地选择 1 只可特殊召唤的「璃拉」怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c9205573.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 这个回合，自己不是恶魔族怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c9205573.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家 tp 注册全局自肃效果 e1，持续至本回合结束
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制过滤函数：禁止从额外卡组特殊召唤种族不是恶魔族的怪兽
function c9205573.splimit(e,c)
	return not c:IsRace(RACE_FIEND) and c:IsLocation(LOCATION_EXTRA)
end
