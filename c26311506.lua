--幻のインセクト女王
local s,id,o=GetID()
-- 初始化卡片效果：注册卡名记述、苏生限制、融合召唤与接触融合手续，以及特殊召唤次数限制e0、召唤限制e1、特召回收效果e2和抗对象光环e3。
function s.initial_effect(c)
	-- 记录此卡的效果文本中记述了卡号40235813（「时间黑魔术师」）。
	aux.AddCodeList(c,40235813)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：需要2只满足s.mfilter条件的怪兽作为融合素材（允许使用融合代替素材）。
	aux.AddFusionProcFunRep(c,s.mfilter,2,true)
	-- 添加接触融合手续：解放自己场上满足s.fsmfiler条件的怪兽即可从额外卡组特殊召唤此卡。
	aux.AddContactFusionProcedure(c,s.fsmfiler(c),LOCATION_MZONE,0,Duel.Release,REASON_SPSUMMON+REASON_MATERIAL)
	-- 自己对「幻之昆虫女王」1回合只能有1次融合召唤或以自身方法进行的特殊召唤（成功时为该玩家登记本回合已特殊召唤的标识）。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_SPSUMMON_SUCCESS)
	e0:SetCondition(s.condition)
	e0:SetOperation(s.regop)
	c:RegisterEffect(e0)
	-- 这张卡不用融合召唤以及把自己场上上述卡解放的方法不能特殊召唤，且自己1回合只能用这些方法特殊召唤1次。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(s.splimit)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤的场合才能发动。从自己的墓地·除外状态的卡之中选1或2张有「时间黑魔术师」的卡名记述的卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ②：只要这张卡在怪兽区域存在，这张卡以外的自己场上的有「时间黑魔术师」的卡名记述的卡不会成为对方的效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(LOCATION_ONFIELD,0)
	e3:SetTarget(s.ittg)
	-- 设置效果值函数为aux.tgoval，使受影响卡片仅不能成为对方卡的效果对象。
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
end
-- 融合素材过滤函数：筛选记述有卡号40235813（「时间黑魔术师」）的怪兽，或地属性·1星的衍生物。
function s.mfilter(c)
	-- 判断卡片是否为记述有卡号40235813（「时间黑魔术师」）的怪兽卡。
	return c:IsType(TYPE_MONSTER) and aux.IsCodeListed(c,40235813)
		or c:IsLevel(1) and c:IsFusionAttribute(ATTRIBUTE_EARTH) and c:IsType(TYPE_TOKEN)
end
-- 接触融合解放素材过滤闭包函数：检查素材是否可为特殊召唤而解放，且控制者本回合尚未特殊召唤过此卡。
function s.fsmfiler(ec)
	return  function(c)
				-- 判断卡片能否因特殊召唤解放，且本回合此卡控制者未登记过本卡ID的全局标识。
				return c:IsReleasable(REASON_SPSUMMON) and Duel.GetFlagEffect(ec:GetControler(),id)==0
			end
end
-- 特殊召唤限制函数：限定只能通过融合召唤（含接触融合）且召唤玩家本回合未特殊召唤过此卡时才能特殊召唤。
function s.splimit(e,se,sp,st)
	-- 判断召唤类型是否包含融合召唤，且玩家sp本回合尚未登记本卡ID的全局标识。
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION and Duel.GetFlagEffect(sp,id)==0
end
-- 登记特殊召唤标识的条件函数：确认此卡是以融合召唤或自身效果特殊召唤成功。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION) or re:GetHandler()==c
end
-- 登记特殊召唤标识的处理函数：为当前玩家注册持续至本回合结束的全局标识。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 为玩家tp注册本卡ID的全局标识效果，持续至本回合结束阶段重置。
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
end
-- 回收目标过滤函数：筛选表侧表示（含墓地）且记述有卡号40235813（「时间黑魔术师」）并可加入手卡的卡。
function s.thfilter(c)
	-- 判断卡片是否为表侧表示（含墓地）、记述有卡号40235813且可以加入手卡。
	return c:IsFaceupEx() and aux.IsCodeListed(c,40235813) and c:IsAbleToHand()
end
-- 效果e2的目标检测与信息设置函数：确认墓地或除外区存在符合条件的卡，并设置加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己墓地或除外状态中是否至少存在1张满足s.thfilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 向引擎登记当前连锁将从自己墓地·除外区把至少1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- 效果e2的效果处理函数：从自己墓地·除外区选1或2张符合条件的卡加入手卡并向对方展示。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送选择要加入手卡的卡片的界面提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从自己墓地·除外区选择1至2张满足s.thfilter且不受王家长眠之谷影响的卡。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,2,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的卡片组g加入其持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开展示加入手卡的卡片组g。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 效果e3的适用范围过滤函数：限定此卡以外且记述有卡号40235813（「时间黑魔术师」）的自己场上卡片。
function s.ittg(e,c)
	-- 判断目标卡c不是此卡自身，且效果文本中记述有卡号40235813。
	return e:GetHandler()~=c and aux.IsCodeListed(c,40235813)
end
