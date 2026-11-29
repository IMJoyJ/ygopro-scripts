--転生炎獣の神域
local s,id,o=GetID()
-- 注册场地魔法的发动效果、①转生连接召唤赋能效果、②炎属性怪兽效果抗性以及③手卡换抽效果
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①③的效果1回合各能使用1次。①：自己把「转生炎兽」连接怪兽连接召唤的场合，可以只用自己场上1只同名的「转生炎兽」连接怪兽作为连接素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetRange(LOCATION_EXTRA)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.linkcon)
	e2:SetOperation(s.linkop)
	e2:SetValue(SUMMON_TYPE_LINK)
	-- ①：只要这张卡在场地区域存在，赋予自己额外卡组的「转生炎兽」连接怪兽仅用1只同名连接怪兽作连接素材的特殊召唤程序效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e3:SetRange(LOCATION_FZONE)
	e3:SetTargetRange(LOCATION_EXTRA,0)
	e3:SetTarget(s.mattg)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ②：只要这张卡在场地区域存在，自己场上的表侧表示「转生炎兽」怪兽不受对方发动的炎属性怪兽的效果影响。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_IMMUNE_EFFECT)
	e4:SetRange(LOCATION_FZONE)
	e4:SetTargetRange(LOCATION_MZONE,0)
	e4:SetTarget(s.indtg)
	e4:SetValue(s.efilter)
	c:RegisterEffect(e4)
	-- ③：自己主要阶段才能发动。从手卡选任意数量的「转生炎兽」卡给对方观看并回到卡组洗切。那之后，自己抽出回去的数量。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,2))
	e5:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_FZONE)
	e5:SetCountLimit(1,id+o)
	e5:SetTarget(s.drtg)
	e5:SetOperation(s.drop)
	c:RegisterEffect(e5)
end
-- 过滤自己场上表侧表示、可作为连接素材且与目标连接怪兽同名的连接怪兽，并确认空位与素材限制
function s.lmfilter(c,lc,tp,og,lmat)
	return c:IsFaceup() and c:IsCanBeLinkMaterial(lc) and c:IsLinkCode(lc:GetCode()) and c:IsLinkType(TYPE_LINK)
		-- 检查该怪兽离场后是否有可用的额外怪兽区空位以及是否符合必须作为连接素材的限制
		and Duel.GetLocationCountFromEx(tp,tp,c,lc)>0 and aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_LMATERIAL)
		and (not og or og:IsContains(c)) and (not lmat or lmat==c)
end
-- ①赋予的连接召唤程序Condition函数：判断自己怪兽区是否存在可作为同名素材的连接怪兽
function s.linkcon(e,c,og,lmat,min,max)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区是否存在至少1只满足条件的「转生炎兽」连接怪兽
	return Duel.IsExistingMatchingCard(s.lmfilter,tp,LOCATION_MZONE,0,1,nil,c,tp,og,lmat)
end
-- ①赋予的连接召唤程序Operation函数：选择1只同名连接怪兽作为连接素材送去墓地
function s.linkop(e,tp,eg,ep,ev,re,r,rp,c,og,lmat,min,max)
	-- 让玩家从自己怪兽区选择1只满足条件的同名连接怪兽作为连接素材
	local mg=Duel.SelectMatchingCard(tp,s.lmfilter,tp,LOCATION_MZONE,0,1,1,nil,c,tp,og,lmat)
	c:SetMaterial(mg)
	-- 将选择的怪兽作为连接召唤的素材送去墓地
	Duel.SendtoGrave(mg,REASON_MATERIAL+REASON_LINK)
end
-- ①赋予效果的Target函数：限定只对「转生炎兽」连接怪兽赋予该召唤规则
function s.mattg(e,c)
	return c:IsSetCard(0x119) and c:IsType(TYPE_LINK)
end
-- ②效果的适用对象函数：限定己方场上表侧表示的「转生炎兽」怪兽获得抗性
function s.indtg(e,c)
	return c:IsSetCard(0x119) and c:IsFaceup()
end
-- ②效果的免疫判定函数：判断效果是否为对方发动的炎属性怪兽的效果
function s.efilter(e,re)
	if re:GetOwnerPlayer()==e:GetHandlerPlayer() or not re:IsActivated() or not re:IsActiveType(TYPE_MONSTER) then return false end
	-- 获取当前正在处理的连锁数量以便遍历各连锁属性
	local ct=Duel.GetCurrentChain()
	for i=1,ct do
		-- 获取第i个连锁的效果以及发动时对应怪兽的属性
		local ce,attr=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_ATTRIBUTE)
		if ce==re then return attr and attr&ATTRIBUTE_FIRE~=0 end
	end
	return re:GetHandler():IsAttribute(ATTRIBUTE_FIRE)
end
-- 过滤手卡中可返回卡组的「转生炎兽」卡
function s.tdfilter(c)
	return c:IsSetCard(0x119) and c:IsAbleToDeck()
end
-- ③效果的Target函数：检查控制者能否抽卡且手卡是否有可回卡组的「转生炎兽」卡
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查控制者当前是否允许抽卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp)
		-- 检查自己手卡是否存在至少1张可返回卡组的「转生炎兽」卡
		and Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 将当前连锁的效果对象玩家设为控制者
	Duel.SetTargetPlayer(tp)
	-- 登记从控制者手卡把至少1张卡返回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
end
-- ③效果的Operation函数：展示手卡任意数量的「转生炎兽」卡并洗回卡组，随后抽出对应数量的卡
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象玩家
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 统计对象玩家手卡中可返回卡组的「转生炎兽」卡总数
	local mct=Duel.GetMatchingGroupCount(s.tdfilter,p,LOCATION_HAND,0,nil)
	if mct==0 then return end
	-- 向对象玩家发送“请选择要返回卡组的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从手卡选择1张至最多全部符合条件的「转生炎兽」卡
	local g=Duel.SelectMatchingCard(p,s.tdfilter,p,LOCATION_HAND,0,1,mct,nil)
	if g:GetCount()==0 then return end
	-- 将所选卡片展示给对方确认
	Duel.ConfirmCards(1-p,g)
	-- 将所选卡片洗回持有者卡组并记录实际回卡组的数量
	local ct=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 手动洗切对象玩家的卡组
	Duel.ShuffleDeck(p)
	-- 中断当前效果处理，使回卡组与随后的抽卡视为不同时处理
	Duel.BreakEffect()
	-- 让对象玩家以效果抽出与回卡组数量相同的卡
	Duel.Draw(p,ct,REASON_EFFECT)
end
