--アーティファクトの解放
-- 效果：
-- 选择自己场上2只名字带有「古遗物」的怪兽才能发动。只用选择的2只怪兽为素材把1只超量怪兽超量召唤。这张卡发动过的回合，名字带有「古遗物」的怪兽以外的自己场上的怪兽不能攻击。此外，这张卡被对方破坏的场合，把手卡1只光属性·5星怪兽给对方观看才能发动。从卡组抽1张卡。
function c56611470.initial_effect(c)
	-- 选择自己场上2只名字带有「古遗物」的怪兽才能发动。只用选择的2只怪兽为素材把1只超量怪兽超量召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c56611470.target)
	e1:SetOperation(c56611470.activate)
	c:RegisterEffect(e1)
	-- 此外，这张卡被对方破坏的场合，把手卡1只光属性·5星怪兽给对方观看才能发动。从卡组抽1张卡。（脚本缺陷/YGO316：e2 为抽卡诱发选发效果，但完全漏设 e2:SetCategory(CATEGORY_DRAW)）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(56611470,0))  --"抽卡"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCondition(c56611470.drcon)
	e2:SetCost(c56611470.drcost)
	e2:SetTarget(c56611470.drtg)
	e2:SetOperation(c56611470.drop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示、「古遗物」(0x97)字段且可以成为效果对象(e)的怪兽
function c56611470.filter(c,e)
	return c:IsFaceup() and c:IsSetCard(0x97) and c:IsCanBeEffectTarget(e)
end
-- 过滤函数：判断额外卡组怪兽 c 能否仅用素材组 mg 中恰好2只怪兽进行超量召唤
function c56611470.xyzfilter(c,mg)
	return c:IsXyzSummonable(mg,2,2)
end
-- 过滤函数：判断怪兽 c 与 mg 中另一只怪兽能否组合出可超量召唤 exg 中某只怪兽的素材
function c56611470.mfilter1(c,mg,exg,tp)
	return mg:IsExists(c56611470.mfilter2,1,c,c,exg,tp)
end
-- 过滤函数：将两张怪兽 c 和 mc 组成卡片组 g，检查 exg 中是否存在可以用 g 超量召唤的怪兽
function c56611470.mfilter2(c,mc,exg,tp)
	local g=Group.FromCards(c,mc)
	return exg:IsExists(Card.IsXyzSummonable,1,nil,g)
end
-- ①效果的 target 函数：发动时检测并选择自己场上2只可作为某只超量怪兽素材的「古遗物」怪兽作为对象，并登记特殊召唤操作信息
function c56611470.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己场上所有符合 filter 条件的表侧表示「古遗物」怪兽组成候选素材组 mg
	local mg=Duel.GetMatchingGroup(c56611470.filter,tp,LOCATION_MZONE,0,nil,e)
	-- 获取自己额外卡组中所有可用 mg 中2只怪兽超量召唤的超量怪兽组成 exg
	local exg=Duel.GetMatchingGroup(c56611470.xyzfilter,tp,LOCATION_EXTRA,0,nil,mg)
	if chk==0 then return mg:IsExists(c56611470.mfilter1,1,nil,mg,exg,tp) end
	-- 向己方玩家发送选择提示信息：请选择要作为超量素材的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	local sg1=mg:FilterSelect(tp,c56611470.mfilter1,1,1,nil,mg,exg,tp)
	local tc1=sg1:GetFirst()
	-- 向己方玩家发送选择提示信息：请选择要作为超量素材的卡（用于选择第2只素材）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	local sg2=mg:FilterSelect(tp,c56611470.mfilter2,1,1,tc1,tc1,exg,tp)
	sg1:Merge(sg2)
	-- 将选中的2只素材卡组 sg1 设为当前连锁的效果对象
	Duel.SetTargetCard(sg1)
	-- 登记本次连锁从自己额外卡组特殊召唤1只怪兽的操作信息(CATEGORY_SPECIAL_SUMMON)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 过滤函数：处理时确认对象卡仍与效果 e 保持联系且为表侧表示
function c56611470.tfilter(c,e)
	return c:IsRelateToEffect(e) and c:IsFaceup()
end
-- ①效果的 activate 处理函数：先施加本回合非「古遗物」怪兽不能攻击的自肃，再确认2只对象仍有效并选择1只超量怪兽只用它们进行超量召唤
function c56611470.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 这张卡发动过的回合，名字带有「古遗物」的怪兽以外的自己场上的怪兽不能攻击。（注：本段代码行还顺带包含了后续辅助函数与 e2 抽卡效果的其余定义）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c56611470.attg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 在己方场地注册该回合内有效的攻击限制效果 e1（非「古遗物」怪兽不能攻击）
	Duel.RegisterEffect(e1,tp)
	-- 获取当前连锁的所有对象卡，并筛选出仍与效果保持联系且处于表侧表示的卡片组 g
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c56611470.tfilter,nil,e)
	if g:GetCount()<2 then return end
	-- 获取自己额外卡组中可以只用当前有效的2只对象 g 超量召唤的超量怪兽组 xyzg
	local xyzg=Duel.GetMatchingGroup(c56611470.xyzfilter,tp,LOCATION_EXTRA,0,nil,g)
	if xyzg:GetCount()>0 then
		-- 向己方玩家发送选择提示信息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local xyz=xyzg:Select(tp,1,1,nil):GetFirst()
		-- 让己方玩家只使用卡片组 g 作为素材将所选超量怪兽 xyz 进行超量召唤
		Duel.XyzSummon(tp,xyz,g)
	end
end
-- 攻击限制效果的 target 过滤函数：影响所有卡名不带有「古遗物」(0x97)字段的怪兽
function c56611470.attg(e,c)
	return not c:IsSetCard(0x97)
end
-- ②效果的 condition 条件函数：判断这张卡是否是在自己控制下被对方破坏
function c56611470.drcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetHandler():IsPreviousControler(tp)
end
-- 过滤函数：筛选光属性、5星且当前处于非公开状态的手卡怪兽
function c56611470.cffilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsLevel(5) and not c:IsPublic()
end
-- ②效果的 cost 代价函数：把手卡1只未公开的光属性·5星怪兽给对方观看并洗切手卡
function c56611470.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检测：检查自己手卡中是否存在至少1只满足条件的未公开光属性·5星怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c56611470.cffilter,tp,LOCATION_HAND,0,1,nil) end
	-- 向己方玩家发送选择提示信息：请选择给对方确认的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让己方玩家从手卡中选择1只满足条件的光属性·5星怪兽
	local g=Duel.SelectMatchingCard(tp,c56611470.cffilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 将所选的卡片 g 展示给对方玩家确认
	Duel.ConfirmCards(1-tp,g)
	-- 洗切己方玩家的手卡
	Duel.ShuffleHand(tp)
end
-- ②效果的 target 函数：检查己方能否抽1张卡，设置对象玩家与抽卡数量，并登记抽卡操作信息
function c56611470.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检测：检查自己是否可以通过效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己(tp)
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数量）设置为 1
	Duel.SetTargetParam(1)
	-- 登记本次连锁让己方抽1张卡的操作信息(CATEGORY_DRAW)。（脚本缺陷/YGO316：此处无条件声明了 CATEGORY_DRAW，但初始化 e2 时完全漏写了 e2:SetCategory(CATEGORY_DRAW)，会导致依赖 GetCategory/IsHasCategory 检测抽卡分类的效果或 AI 漏判）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的 operation 处理函数：读取对象玩家与抽卡数量并执行抽卡
function c56611470.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁记录的对象玩家 p 和对象参数 d（抽卡数量）
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 通过效果抽 d 张卡(REASON_EFFECT)
	Duel.Draw(p,d,REASON_EFFECT)
end
