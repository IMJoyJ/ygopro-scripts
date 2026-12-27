--デコード・トーカー・ヒートソウル
-- 效果：
-- 属性不同的电子界族怪兽2只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡的攻击力上升这张卡所连接区的怪兽数量×500。
-- ②：自己·对方回合，支付1000基本分才能发动。自己抽1张。自己基本分是2000以下的场合，可以再让以下效果适用。
-- ●场上的这张卡除外，除「解码语者·炽热之魂」外的1只连接3以下的电子界族怪兽从额外卡组特殊召唤。
function c61245672.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加连接召唤手续：素材为2～3只满足lcheck（属性各不相同）的电子界族怪兽
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_CYBERSE),2,3,c61245672.lcheck)
	-- ①：这张卡的攻击力上升这张卡所连接区的怪兽数量×500。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(c61245672.atkval)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己·对方回合，支付1000基本分才能发动。自己抽1张。自己基本分是2000以下的场合，可以再让以下效果适用。●场上的这张卡除外，除「解码语者·炽热之魂」外的1只连接3以下的电子界族怪兽从额外卡组特殊召唤。（注：e2:SetCategory漏标CATEGORY_REMOVE，详见第58行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(61245672,0))
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMING_MAIN_END+TIMING_END_PHASE)
	e2:SetCountLimit(1,61245672)
	e2:SetCost(c61245672.drcost)
	e2:SetTarget(c61245672.drtg)
	e2:SetOperation(c61245672.drop)
	c:RegisterEffect(e2)
end
-- 定义连接素材检查函数lcheck，确保所选素材的属性种类数等于素材总数（属性各不相同）
function c61245672.lcheck(g)
	return g:GetClassCount(Card.GetLinkAttribute)==g:GetCount()
end
-- 定义攻击力加成数值函数atkval，返回这张卡所连接区的怪兽数量乘以500
function c61245672.atkval(e,c)
	return c:GetLinkedGroupCount()*500
end
-- 效果②的Cost回调：检查并支付1000基本分作为发动代价
function c61245672.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己是否可以支付1000点基本分
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让发动玩家支付1000点基本分
	Duel.PayLPCost(tp,1000)
end
-- 定义过滤函数cfilter，筛选除同名卡外、连接3以下、电子界族、可从额外卡组特召且在mc离场后有可用格子的连接怪兽
function c61245672.cfilter(c,e,tp,mc)
	return c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_LINK) and c:IsLinkBelow(3) and not c:IsCode(61245672)
		-- 检查该额外卡组怪兽可否被特殊召唤，以及假设mc（本卡）离场后额外怪兽区/连接区是否有可用空格
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 效果②的Target回调：检查抽卡可行性，设置对象玩家与抽卡张数参数，并声明抽卡操作信息
function c61245672.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己是否可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为发动玩家tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为抽卡数量1
	Duel.SetTargetParam(1)
	-- 设置当前连锁的抽卡（CATEGORY_DRAW）操作信息：由tp抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果②的Operation回调：先抽1张；若LP≤2000且满足除外与特召条件并选择适用，则除外自身并从额外卡组特召1只连接3以下电子界族怪兽（注：e2:SetCategory漏标CATEGORY_REMOVE，详见第58行）
function c61245672.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 从当前连锁信息中取出对象玩家p与抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 执行效果抽卡，并在成功抽卡后检查LP是否2000以下、本卡是否仍与效果关联且可被除外
	if Duel.Draw(p,d,REASON_EFFECT)~=0 and Duel.GetLP(tp)<=2000 and c:IsRelateToEffect(e) and c:IsAbleToRemove()
		-- 检查额外卡组是否存在满足cfilter条件（腾出本卡位置后可特召）的连接3以下电子界族怪兽
		and Duel.IsExistingMatchingCard(c61245672.cfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
		-- 弹窗询问发动玩家是否继续适用除外自身并从额外卡组特殊召唤的追加效果
		and Duel.SelectYesNo(tp,aux.Stringid(61245672,1)) then  --"是否特殊召唤？"
		-- 中断效果处理，使之后的除外与特殊召唤视为与抽卡不同时处理
		Duel.BreakEffect()
		-- 将场上的本卡表侧除外并确认其已进入除外区。【缺陷 YGO402】此处以REASON_EFFECT执行Duel.Remove，但e2:SetCategory仅设置了CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，漏标CATEGORY_REMOVE；虽属可选追加分支且未在drtg设SetOperationInfo，但既然已声明CATEGORY_SPECIAL_SUMMON，应一并补上CATEGORY_REMOVE以保证依赖HasCategory的效果与提示识别准确
		if Duel.Remove(c,POS_FACEUP,REASON_EFFECT)~=0 and c:IsLocation(LOCATION_REMOVED) then
			-- 从额外卡组选择1只满足cfilter条件的连接3以下电子界族怪兽
			local g=Duel.SelectMatchingCard(tp,c61245672.cfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
			-- 将选中的怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
