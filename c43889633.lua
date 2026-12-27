--忘却の海底神殿
-- 效果：
-- 只要这张卡在场上存在，这张卡的卡名当作「海」使用。1回合1次，可以选择自己场上表侧表示存在的1只4星以下的鱼族·海龙族·水族怪兽从游戏中除外。这个效果除外的怪兽在自己的结束阶段时在场上特殊召唤。
function c43889633.initial_effect(c)
	-- 记录本卡文本中记载了卡名「海」(22702055)
	aux.AddCodeList(c,22702055)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 1回合1次，可以选择自己场上表侧表示存在的1只4星以下的鱼族·海龙族·水族怪兽从游戏中除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43889633,1))  --"除外"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1)
	e2:SetTarget(c43889633.target)
	e2:SetOperation(c43889633.operation)
	c:RegisterEffect(e2)
	-- 注册永续效果：只要这张卡在魔法与陷阱区域表侧存在，卡名当作「海」(22702055)使用
	aux.EnableChangeCode(c,22702055)
	-- 这个效果除外的怪兽在自己的结束阶段时在场上特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(43889633,2))  --"特殊召唤"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetCountLimit(1)
	e3:SetCondition(c43889633.spcon)
	e3:SetTarget(c43889633.sptg)
	e3:SetOperation(c43889633.spop)
	c:RegisterEffect(e3)
end
-- 除外对象筛选函数：筛选表侧表示、4星以下、鱼族·海龙族·水族且可以被除外的怪兽
function c43889633.filter(c)
	return c:IsFaceup() and c:IsLevelBelow(4) and c:IsRace(RACE_FISH+RACE_SEASERPENT+RACE_AQUA) and c:IsAbleToRemove()
end
-- 除外效果目标函数：校验合法性、选择1只自己场上的对象怪兽并设置除外操作信息
function c43889633.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c43889633.filter(chkc) end
	-- 校验自己怪兽区是否存在至少1只满足条件的怪兽可作为除外对象
	if chk==0 then return Duel.IsExistingTarget(c43889633.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方玩家发送“请选择要除外的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 选择自己怪兽区1只符合条件的怪兽并设为当前连锁对象，存入卡片组g
	local g=Duel.SelectTarget(tp,c43889633.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置当前连锁的除外操作信息（对象为g，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 除外效果处理函数：将对象怪兽表侧除外，并写入带本卡FieldID的标记以供结束阶段回收
function c43889633.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一效果对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查对象仍与本效果有联系且为鱼族·海龙族·水族后，将其以表侧表示因效果除外，并确认其已进入除外区
	if tc and tc:IsRelateToEffect(e) and tc:IsRace(RACE_FISH+RACE_SEASERPENT+RACE_AQUA) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_REMOVED) then
		local fid=e:GetHandler():GetFieldID()
		tc:RegisterFlagEffect(43889634,RESET_EVENT+RESETS_STANDARD,0,1,fid)
	end
end
-- 特召筛选函数：筛选带有标记43889634且标签值等于本卡当前FieldID的卡片
function c43889633.spfilter(c,fid)
	return c:GetFlagEffect(43889634)~=0 and c:GetFlagEffectLabel(43889634)==fid
end
-- 结束阶段特召触发条件函数：判断当前是否为自己回合且除外区存在本卡效果除外的怪兽
function c43889633.spcon(e,tp,eg,ep,ev,re,r,rp)
	local fid=e:GetHandler():GetFieldID()
	-- 检查当前回合玩家是否为控制者自己，且双方除外区是否存在至少1只带对应FieldID标记的怪兽
	return Duel.GetTurnPlayer()==tp and Duel.IsExistingMatchingCard(c43889633.spfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil,fid)
end
-- 结束阶段特召目标函数：必发效果始终返回true，获取待特召怪兽组并设置特召操作信息
function c43889633.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local fid=e:GetHandler():GetFieldID()
	-- 获取双方除外区中所有带本卡对应FieldID标记的怪兽卡片组
	local tg=Duel.GetMatchingGroup(c43889633.spfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,nil,fid)
	-- 【真实缺陷/YGO316】此处声明了CATEGORY_SPECIAL_SUMMON操作信息，但initial_effect注册e3时完全漏写了e3:SetCategory(CATEGORY_SPECIAL_SUMMON)，会导致依赖GetCategory()判定特殊召唤效果的卡片效果/AI无法识别本效果；应在e3注册处补上SetCategory(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tg,1,0,0)
end
-- 结束阶段特召处理函数：检索除外区中带对应FieldID标记的怪兽并全部表侧特殊召唤到自己场上
function c43889633.spop(e,tp,eg,ep,ev,re,r,rp)
	local fid=e:GetHandler():GetFieldID()
	-- 重新获取双方除外区中所有带本卡对应FieldID标记的怪兽卡片组
	local tg=Duel.GetMatchingGroup(c43889633.spfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,nil,fid)
	if #tg>0 then
		-- 将满足条件的怪兽组全部以表侧表示通常特殊召唤到自己场上
		Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
	end
end
