--獣神王バルバロス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把等级合计直到8以上的自己场上的怪兽解放才能发动。这张卡从手卡特殊召唤。
-- ②：从自己墓地以及自己场上的表侧表示怪兽之中把1只「巴巴罗斯」怪兽除外，以对方场上2张卡为对象才能发动。那些卡破坏。
-- ③：这张卡可以向对方怪兽全部各作1次攻击。
function c63972571.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：把等级合计直到8以上的自己场上的怪兽解放才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63972571,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,63972571)
	e1:SetCost(c63972571.spcost)
	e1:SetTarget(c63972571.sptg)
	e1:SetOperation(c63972571.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：从自己墓地以及自己场上的表侧表示怪兽之中把1只「巴巴罗斯」怪兽除外，以对方场上2张卡为对象才能发动。那些卡破坏。（注：destg中误将aux.TRUE拼写为aux.TURE，详见该行注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(63972571,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,63972572)
	e2:SetCost(c63972571.descost)
	e2:SetTarget(c63972571.destg)
	e2:SetOperation(c63972571.desop)
	c:RegisterEffect(e2)
	-- ③：这张卡可以向对方怪兽全部各作1次攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_ATTACK_ALL)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 过滤可作为①效果解放代价的怪兽：必须具有等级(1以上)，且为自己场上的怪兽或受代替解放等影响的对方表侧表示怪兽
function c63972571.rfilter(c,tp)
	return c:IsLevelAbove(1) and (c:IsControler(tp) or c:IsFaceup())
end
-- ①效果解放组合校验：检查已选怪兽组的等级合计是否刚好大于等于8，且解放后自己主要怪兽区仍有空位可供本卡特殊召唤
function c63972571.fselect(g,tp)
	-- 设置当前已选中的怪兽组用于CheckWithSumGreater的“刚好大于等于8”子集求和判定
	Duel.SetSelectedCard(g)
	-- 检查所选怪兽组等级合计是否刚好大于等于8，并验证解放后自己主要怪兽区仍有空位且这些怪兽均可被解放
	return g:CheckWithSumGreater(Card.GetLevel,8) and aux.mzctcheckrel(g,tp)
end
-- ①效果发动代价：从可用解放怪兽组中选择等级合计达到8以上的组合，处理代替解放效果次数后全部解放
function c63972571.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己可解放的非上级召唤用怪兽组并按等级及控制权/表侧条件筛选
	local g=Duel.GetReleaseGroup(tp):Filter(c63972571.rfilter,nil,tp)
	if chk==0 then return g:CheckSubGroup(c63972571.fselect,1,g:GetCount(),tp) end
	-- 向玩家发送提示消息：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local rg=g:SelectSubGroup(tp,c63972571.fselect,false,1,g:GetCount(),tp)
	-- 若解放组合中包含借由「黯黑世界-暗影敌托邦-」等效果代替解放的对方怪兽，扣减对应代替解放效果的使用次数
	aux.UseExtraReleaseCount(rg,tp)
	-- 将选中的怪兽组作为发动代价解放
	Duel.Release(rg,REASON_COST)
end
-- ①效果发动合法性检查：确认自身可被特殊召唤并登记特殊召唤操作信息
function c63972571.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：本次效果将特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理：若这张卡仍与效果有联系，则从手卡表侧表示特殊召唤到自己场上
function c63972571.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤②效果的除外代价卡：必须是「巴巴罗斯」怪兽，位于墓地或场上表侧表示，且可作为代价除外
function c63972571.cfilter(c)
	return c:IsSetCard(0x13e) and c:IsType(TYPE_MONSTER) and (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE))
		and c:IsAbleToRemoveAsCost()
end
-- ②效果发动代价：检查并从自己场上表侧表示怪兽或墓地中把1只「巴巴罗斯」怪兽表侧除外
function c63972571.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区或墓地是否存在至少1只满足条件的「巴巴罗斯」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c63972571.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	-- 向玩家发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己怪兽区或墓地选择1只符合条件的「巴巴罗斯」怪兽
	local g=Duel.SelectMatchingCard(tp,c63972571.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的「巴巴罗斯」怪兽作为发动代价表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果取对象与合法性检查：确认并选择对方场上2张卡作为破坏对象，登记破坏操作信息；【脚本缺陷(LUA102)】第72/74行误将aux.TRUE拼写为aux.TURE
function c63972571.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查对方场上是否存在至少2张可成为对象的卡；【脚本缺陷(LUA102)】此处误将aux.TRUE拼写为aux.TURE（求值为nil），因ocgcore/libduel.cpp允许IsExistingTarget过滤参数为nil并视作不过滤，运行时碰巧未崩溃但属明显拼写错误，应修正为aux.TRUE
	if chk==0 then return Duel.IsExistingTarget(aux.TURE,tp,0,LOCATION_ONFIELD,2,nil) end
	-- 向玩家发送提示消息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择对方场上2张卡作为破坏对象；【脚本缺陷(LUA102)】此处误将aux.TRUE拼写为aux.TURE（求值为nil），因ocgcore/libduel.cpp允许SelectTarget过滤参数为nil并视作不过滤，运行时碰巧未崩溃但属明显拼写错误，应修正为aux.TRUE
	local g=Duel.SelectTarget(tp,aux.TURE,tp,0,LOCATION_ONFIELD,2,2,nil)
	-- 设置操作信息：本次效果将破坏刚刚选为对象的2张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
end
-- ②效果处理：筛出仍与本次效果保持联系的对象卡并将其破坏
function c63972571.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁发动时选定的对象卡组，并过滤保留仍与该效果有联系的卡片
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 将仍与效果有联系的对象卡以效果原因破坏
	Duel.Destroy(tg,REASON_EFFECT)
end
