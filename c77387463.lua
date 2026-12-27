--方界帝ヴァルカン・ドラグニー
-- 效果：
-- 这张卡不能通常召唤。把自己场上2只「方界」怪兽送去墓地的场合可以特殊召唤。
-- ①：这个方法特殊召唤的这张卡的攻击力上升1600。
-- ②：这张卡从手卡的特殊召唤成功的场合发动。给与对方800伤害。
-- ③：这张卡战斗的伤害步骤结束时，以自己墓地最多3只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界超帝 死雷之印陀罗」加入手卡。
function c77387463.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把自己场上2只表侧表示的「方界」怪兽送去墓地的场合可以特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c77387463.spcon)
	e2:SetTarget(c77387463.sptg)
	e2:SetOperation(c77387463.spop)
	c:RegisterEffect(e2)
	-- ②：这张卡从手卡特殊召唤的场合发动。给与对方800伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCondition(c77387463.damcon)
	e3:SetTarget(c77387463.damtg)
	e3:SetOperation(c77387463.damop)
	c:RegisterEffect(e3)
	-- ③：这张卡进行战斗的伤害步骤结束时，以自己墓地最多3只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界超帝 死雷之印陀罗」加入手卡。【脚本缺陷/YGO402】效果e4的SetCategory仅写了SPECIAL_SUMMON+TOHAND+SEARCH，漏写CATEGORY_TOGRAVE（同时sptg2也未登记CATEGORY_TOGRAVE的SetOperationInfo）
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetTarget(c77387463.sptg2)
	e4:SetOperation(c77387463.spop2)
	c:RegisterEffect(e4)
end
-- 定义特殊召唤素材筛选函数：自己场上表侧表示、卡名带有「方界」（0xe3）且可作为代价送去墓地的怪兽
function c77387463.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xe3) and c:IsAbleToGraveAsCost()
end
-- 定义特殊召唤手续的条件函数：检查自己怪兽区是否存在2只满足条件且送去墓地后仍有空位的「方界」怪兽
function c77387463.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己怪兽区所有满足条件的表侧「方界」怪兽
	local mg=Duel.GetMatchingGroup(c77387463.filter,tp,LOCATION_MZONE,0,nil)
	-- 检查是否存在2只「方界」怪兽的组合使得送去墓地后自己怪兽区仍有可用空位
	return mg:CheckSubGroup(aux.mzctcheck,2,2,tp)
end
-- 定义特殊召唤手续的目标选择函数：让玩家选择2只满足条件的「方界」怪兽并暂存至LabelObject
function c77387463.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区所有满足条件的表侧「方界」怪兽
	local mg=Duel.GetMatchingGroup(c77387463.filter,tp,LOCATION_MZONE,0,nil)
	-- 提示自己选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从可选怪兽中选择2只（允许取消）且确保送去墓地后有可用怪兽区空位
	local sg=mg:SelectSubGroup(tp,aux.mzctcheck,true,2,2,tp)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 定义特殊召唤手续的操作函数：将选中的2只怪兽送去墓地并给予这张卡攻击力上升1600的效果
function c77387463.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将选中的2只怪兽作为特殊召唤手续送去墓地
	Duel.SendtoGrave(g,REASON_SPSUMMON)
	g:DeleteGroup()
	-- ①：这个方法特殊召唤的这张卡的攻击力上升1600。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(1600)
	e1:SetReset(RESET_EVENT+0xff0000)
	c:RegisterEffect(e1)
end
-- 定义烧血效果的触发条件：确认这张卡是从手卡特殊召唤的
function c77387463.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND)
end
-- 定义烧血效果的发动处理函数：必发发动，设定对象玩家为对方、伤害数值800并登记操作信息
function c77387463.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的对象参数设置为800
	Duel.SetTargetParam(800)
	-- 登记操作信息，表示预计给与对方800点伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,800)
end
-- 定义烧血效果的处理函数：读取对象玩家与伤害值并造成效果伤害
function c77387463.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p和伤害数值d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因给与玩家p造成d点（800）伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 定义苏生筛选函数：卡号为15610297（「方界胤 毗贾姆」）且可被特殊召唤的怪兽
function c77387463.spfilter(c,e,tp)
	return c:IsCode(15610297) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义③效果发动处理函数前半部分：检查对象合法性及自身离开后有空位、自身仍在战斗联系内且墓地存在「方界胤 毗贾姆」
function c77387463.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c77387463.spfilter(chkc,e,tp) end
	-- 发动时检查这张卡离开怪兽区后自己是否至少有1个空位且这张卡是否仍在战斗联系中
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler(),tp)>0 and c:IsRelateToBattle()
		-- 检查自己墓地是否至少存在1只可作为对象的「方界胤 毗贾姆」
		and Duel.IsExistingTarget(c77387463.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	local ft=3
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 计算本次最多可选的对象数量：取3（受青眼精灵龙限制时为1）与自身离开后可用怪兽区空位数的较小值
	ft=math.min(ft,(Duel.GetMZoneCount(tp,e:GetHandler(),tp)))
	-- 提示自己选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1至ft只「方界胤 毗贾姆」作为对象
	local g=Duel.SelectTarget(tp,c77387463.spfilter,tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
	-- 登记操作信息，表示预计特殊召唤所选的墓地对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- 定义检索筛选函数：卡号为3775068（「方界超帝 死雷之印陀罗」）且可以加入手卡的卡
function c77387463.thfilter(c)
	return c:IsCode(3775068) and c:IsAbleToHand()
end
-- 定义③效果处理函数：先将自身送去墓地，再将仍与效果联系的对象怪兽特殊召唤，成功后可选从卡组检索1只「方界超帝 死雷之印陀罗」加入手卡
function c77387463.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡与效果失去联系或未能以效果原因送去墓地则中止后续处理。【脚本缺陷/YGO402】此处调用Duel.SendtoGrave但效果e4的SetCategory未包含CATEGORY_TOGRAVE（漏标送墓分类，且sptg2也未设CATEGORY_TOGRAVE的SetOperationInfo），应在e4初始化时补写CATEGORY_TOGRAVE
	if not c:IsRelateToEffect(e) or Duel.SendtoGrave(c,REASON_EFFECT)==0 then return end
	-- 获取自己当前可用的怪兽区域空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 从连锁对象中筛选出仍与本效果保持联系的怪兽
	local sg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if sg:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	if sg:GetCount()>ft then
		-- 当对象数量超过当前可用怪兽区空位时，提示选择实际要特殊召唤的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		sg=sg:Select(tp,ft,ft,nil)
	end
	-- 将筛选出的「方界胤 毗贾姆」表侧表示特殊召唤到自己场上，并判断是否成功特召
	if Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取自己卡组中所有可加入手卡的「方界超帝 死雷之印陀罗」
		local g=Duel.GetMatchingGroup(c77387463.thfilter,tp,LOCATION_DECK,0,nil)
		-- 若卡组存在可检索的「方界超帝 死雷之印陀罗」，则询问是否将其加入手卡
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(77387463,0)) then  --"是否把1只「方界超帝 死雷之印陀罗」加入手卡？"
			-- 中断当前效果处理，使特殊召唤与后续检索视为不同时进行
			Duel.BreakEffect()
			-- 提示自己选择要加入手卡的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			g=g:Select(tp,1,1,nil)
			-- 将选中的「方界超帝 死雷之印陀罗」以效果原因加入自己手卡（因来自己方卡组，传tp与nil等效，通常惯用nil）
			Duel.SendtoHand(g,tp,REASON_EFFECT)
			-- 向对方展示加入手卡的卡片
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
